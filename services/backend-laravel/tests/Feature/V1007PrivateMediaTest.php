<?php

namespace Tests\Feature;

use App\Models\DatingMatch;
use App\Models\MediaAsset;
use App\Models\MediaProcessingJob;
use App\Models\User;
use App\Services\Accounts\DeviceSessions;
use App\Services\LiveConsentService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class V1007PrivateMediaTest extends TestCase
{
    use RefreshDatabase;
    use \Tests\Support\CreatesAcceptedMainMatch;

    private User $sender;

    private User $recipient;

    private const PNG = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a2ioAAAAASUVORK5CYII=';

    protected function setUp(): void
    {
        parent::setUp();
        config(['restoration.enabled' => true, 'media.disk' => 'v1007']);
        // Keep the real throttle middleware, with a distinct fixture identity/IP per test run.
        $identity = random_int(1000000, 2000000);
        $this->withServerVariables(['REMOTE_ADDR' => '127.'.random_int(1, 254).'.'.random_int(1, 254).'.'.random_int(1, 254)]);
        Storage::fake('v1007');
        $this->sender = User::factory()->create(['id' => $identity, 'phone' => '19900000751', 'disabled' => false, 'is_synthetic' => false]);
        $this->recipient = User::factory()->create(['phone' => '19900000752', 'disabled' => false, 'is_synthetic' => false]);
        $this->createAcceptedMatchContext($this->sender, $this->recipient);
        $service = app(LiveConsentService::class);
        $service->transition($this->sender->id, $this->recipient->id, 'connection', 'request', 0);
        $service->transition($this->recipient->id, $this->sender->id, 'connection', 'accept', 1);
        $service->transition($this->sender->id, $this->recipient->id, 'consent', 'request', 0);
        $service->transition($this->recipient->id, $this->sender->id, 'consent', 'accept', 1);
        Sanctum::actingAs($this->sender);
    }

    private function image(): UploadedFile
    {
        return UploadedFile::fake()->createWithContent('fixture.png', base64_decode(self::PNG));
    }

    private function upload(): MediaAsset
    {
        $response = $this->post('/api/v1/media', ['media_type' => 'image', 'file' => $this->image()], ['Accept' => 'application/json'])->assertOk();

        return MediaAsset::findOrFail($response->json('asset.id'));
    }

    public function test_relationship_private_image_uses_authenticated_content_url(): void
    {
        config(['media.disk' => 'v1011_relationship']);
        Storage::fake('v1011_relationship');
        $response = $this->post('/api/v1/media', [
            'media_type' => 'image',
            'file' => $this->image(),
        ], ['Accept' => 'application/json'])->assertOk();
        $id = $response->json('asset.id');
        $this->assertSame('/api/v1/media/'.$id.'/content', parse_url($response->json('asset.public_url'), PHP_URL_PATH));
    }

    public function test_private_image_retries_are_bound_to_owner_and_original_bytes(): void
    {
        $authenticate = function (User $actor): void {
            auth('sanctum')->forgetUser();
            auth('web')->forgetUser();
            $this->app['auth']->forgetGuards();
            $tokens = app(DeviceSessions::class)->issue($actor, successfulLogin: true);
            $this->withToken($tokens['access_token']);
        };
        $authenticate($this->sender);
        $key = '047cd735-bd7a-4daa-9bb7-7a55b44b8334';
        $upload = fn (UploadedFile $image) => $this->post('/api/v1/media', [
            'media_type' => 'image', 'file' => $image, 'client_upload_id' => $key,
            'sha256' => str_repeat('0', 64),
        ], ['Accept' => 'application/json']);

        $first = $upload($this->image())->assertOk()->json('asset.id');
        $upload($this->image())->assertOk()->assertJsonPath('asset.id', $first);
        $this->assertDatabaseCount('media_assets', 1);
        $this->assertCount(1, Storage::disk('v1007')->allFiles());
        $upload(UploadedFile::fake()->createWithContent('fixture.png', base64_decode(self::PNG).'different'))->assertConflict();
        $this->assertDatabaseCount('media_assets', 1);
        $asset = MediaAsset::findOrFail($first);
        $this->assertSame(base64_decode(self::PNG), Storage::disk('v1007')->get($asset->storage_key));

        $authenticate($this->recipient);
        $second = $upload($this->image())->assertOk()->json('asset.id');
        $this->assertNotSame($first, $second);
        $this->assertDatabaseCount('media_assets', 2);
    }

    public function test_private_image_retry_recovers_file_after_registration_rolls_back(): void
    {
        auth('sanctum')->forgetUser();
        auth('web')->forgetUser();
        $this->app['auth']->forgetGuards();
        $tokens = app(DeviceSessions::class)->issue($this->sender, successfulLogin: true);
        $this->withToken($tokens['access_token']);
        $key = '9db13c24-809d-49e4-a3fd-f9b41daaecef';
        $upload = fn () => $this->post('/api/v1/media', [
            'media_type' => 'image', 'file' => $this->image(), 'client_upload_id' => $key,
        ], ['Accept' => 'application/json']);
        $interrupt = true;
        Event::listen('eloquent.creating: '.MediaProcessingJob::class, function () use (&$interrupt) {
            if ($interrupt) {
                throw new \RuntimeException('Synthetic registration interruption');
            }
        });

        $upload()->assertServerError();
        $this->assertDatabaseCount('media_assets', 0);
        $this->assertDatabaseCount('media_processing_jobs', 0);
        $this->assertCount(1, Storage::disk('v1007')->allFiles());

        $interrupt = false;
        $id = $upload()->assertOk()->assertJsonPath('asset.status', 'ready')->json('asset.id');
        $upload()->assertOk()->assertJsonPath('asset.id', $id);
        $this->assertDatabaseCount('media_assets', 1);
        $this->assertDatabaseCount('media_processing_jobs', 2);
        $this->assertCount(1, Storage::disk('v1007')->allFiles());
        $asset = MediaAsset::findOrFail($id);
        $this->assertSame(base64_decode(self::PNG), Storage::disk('v1007')->get($asset->storage_key));

        $disk = Storage::disk('v1007');
        $disk->delete($asset->storage_key);
        $upload()->assertStatus(503);
        $disk->put($asset->storage_key, base64_decode(self::PNG));
        $upload()->assertOk()->assertJsonPath('asset.id', $id);

        $asset->update(['status' => 'processing']);
        $upload()->assertStatus(503);
        $asset->update(['status' => 'deleted']);
        $upload()->assertConflict();
        $this->assertDatabaseCount('media_processing_jobs', 2);
    }

    public function test_private_attachment_download_requires_current_participant_consent(): void
    {
        $asset = $this->upload();
        $path = '/api/v1/media/'.$asset->id.'/content';
        $this->assertSame($path, parse_url($asset->public_url, PHP_URL_PATH));
        $sent = $this->postJson('/api/v1/messages', [
            'receiver_id' => $this->recipient->id, 'content' => 'private fixture', 'attachment_ids' => [$asset->id],
        ])->assertOk();
        $this->assertSame($path, parse_url($sent->json('message.attachments.0.media_asset.public_url'), PHP_URL_PATH));
        Sanctum::actingAs($this->recipient);
        $download = $this->get($path)->assertOk();
        $this->assertSame(base64_decode(self::PNG), file_get_contents($download->baseResponse->getFile()->getPathname()));
        $third = User::factory()->create(['phone' => '19900000753', 'disabled' => false]);
        Sanctum::actingAs($third);
        $this->get($path)->assertNotFound();
        auth('sanctum')->forgetUser();
        auth('web')->forgetUser();
        $this->app['auth']->forgetGuards();
        // The accepted route runs auth:sanctum before private-media lookup.
        $guest = $this->get($path)->assertUnauthorized();
        $this->assertStringNotContainsString(base64_decode(self::PNG), $guest->getContent());
        $this->assertStringNotContainsString($asset->storage_key, $guest->getContent());
        app(LiveConsentService::class)->transition($this->recipient->id, $this->sender->id, 'consent', 'revoke', 2);
        Sanctum::actingAs($this->recipient);
        $this->get($path)->assertNotFound();
        $this->assertStringContainsString('private', $download->headers->get('Cache-Control'));
        $this->assertStringContainsString('no-store', $download->headers->get('Cache-Control'));
    }

    public function test_client_alias_or_overwrite_fields_are_rejected_with_and_without_file(): void
    {
        $asset = $this->upload();
        $before = $asset->getRawOriginal();
        $bytes = Storage::disk('v1007')->get($asset->storage_key);
        foreach (['storage_key' => $asset->storage_key, 'public_url' => $asset->public_url] as $field => $value) {
            foreach ([false, true] as $withFile) {
                $payload = ['media_type' => 'image', $field => $value];
                if ($withFile) {
                    $payload['file'] = $this->image();
                }
                $this->post('/api/v1/media', $payload, ['Accept' => 'application/json'])->assertUnprocessable();
                $this->assertSame($before, $asset->fresh()->getRawOriginal());
                $this->assertSame($bytes, Storage::disk('v1007')->get($asset->storage_key));
                $this->assertDatabaseCount('media_assets', 1);
            }
        }
    }

    public function test_public_disk_asset_cannot_be_injected_as_live_attachment(): void
    {
        Storage::fake('public');
        Storage::disk('public')->put('injected.png', base64_decode(self::PNG));
        $asset = MediaAsset::create([
            'owner_user_id' => $this->sender->id, 'media_type' => 'image', 'storage_provider' => 'local',
            'storage_disk' => 'public', 'storage_key' => 'injected.png', 'status' => 'uploaded',
            'mime_type' => 'image/png', 'size_bytes' => strlen(base64_decode(self::PNG)),
        ]);
        $this->postJson('/api/v1/messages', [
            'receiver_id' => $this->recipient->id, 'content' => 'denied', 'attachment_ids' => [$asset->id],
        ])->assertUnprocessable();
        $this->assertDatabaseCount('chat_messages', 0);
    }

    public function test_upload_fails_closed_without_private_disk_configuration(): void
    {
        config(['media.disk' => 'public']);
        $this->post('/api/v1/media', ['media_type' => 'image', 'file' => $this->image()], ['Accept' => 'application/json'])->assertUnprocessable();
        $this->assertDatabaseCount('media_assets', 0);
    }
}
