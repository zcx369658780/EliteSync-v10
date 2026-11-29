<?php

namespace Tests\Feature;

use App\Models\AppReleaseVersion;
use App\Services\Admin\ReleaseManagement;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Tests\TestCase;

final class FormalReleaseLifecycleTest extends TestCase
{
    use RefreshDatabase;

    private function record(array $changes = []): array
    {
        return array_replace([
            'version_name' => '10.2.0', 'version_code' => 1020000,
            'min_supported_version_name' => '10.1.0',
            'download_url' => 'https://downloads.example.invalid/elitesync.apk',
            'sha256' => str_repeat('a', 64), 'changelog' => 'Local release fixture',
        ], $changes);
    }

    public function test_plan_reads_current_and_validates_target_without_creating_any_rows(): void
    {
        $service = app(ReleaseManagement::class);
        $plan = $service->plan('android', 'stable', $this->record());
        $this->assertSame(0, $plan['revision']);
        $this->assertNull($plan['active']);
        $this->assertSame(1020000, $plan['proposed_version_code']);
        $this->assertDatabaseCount('app_release_versions', 0);
        $this->assertDatabaseMissing('admin_versions', ['key' => 'releases:android:stable']);
        $this->assertDatabaseCount('admin_operation_audits', 0);
    }

    public function test_formal_stage_rejects_bad_url_sha_minimum_and_duplicate_identity(): void
    {
        $service = app(ReleaseManagement::class);
        foreach ([
            ['download_url' => 'http://downloads.example.invalid/a.apk'],
            ['download_url' => 'http://127.0.0.1:8000/a.apk'],
            ['download_url' => 'https://127.0.0.1/a.apk'],
            ['download_url' => 'https://actor@downloads.example.invalid/a.apk'],
            ['sha256' => 'not-a-digest'],
            ['min_supported_version_name' => '10.2.1'],
        ] as $invalid) {
            try {
                $service->stage('android', 'stable', $this->record($invalid), 0, 0, 'fixture');
                $this->fail('Invalid publication accepted');
            } catch (ValidationException) {
                $this->assertDatabaseCount('app_release_versions', 0);
                $this->assertDatabaseCount('admin_operation_audits', 0);
            }
        }
        $service->stage('android', 'stable', $this->record(), 0, 0, 'fixture');
        foreach ([
            $this->record(['version_name' => '10.2.1']),
            $this->record(['version_name' => '10.02.00', 'version_code' => 1020001]),
        ] as $duplicate) {
            try {
                $service->stage('android', 'stable', $duplicate, 1, 0, 'fixture');
                $this->fail('Duplicate version accepted');
            } catch (ValidationException) {
                $this->assertDatabaseCount('app_release_versions', 1);
                $this->assertDatabaseCount('admin_operation_audits', 1);
            }
        }
    }

    public function test_stage_activate_and_rollback_are_separate_with_optimistic_guards(): void
    {
        $service = app(ReleaseManagement::class);
        $sha = str_repeat('a', 64);
        $first = $service->stage('android', 'stable', $this->record(), 0, 0, 'fixture');
        $this->assertFalse($first->is_active);
        $this->assertNull($first->published_at);
        $this->assertSame([], $service->plan('android', 'stable')['rollback_versions']);
        $service->transition('android', 'stable', 'first-activate', 1020000, $sha, 1, 0, 'fixture',
            'owner-fixture', 'recovery-fixture');
        $next = $service->stage('android', 'stable', $this->record([
            'version_name' => '10.2.1', 'version_code' => 1020100, 'sha256' => str_repeat('b', 64),
        ]), 2, 1020000, 'fixture');
        $this->assertTrue($first->refresh()->is_active);
        $this->assertFalse($next->is_active);
        foreach ([[2, 1020000, str_repeat('b', 64)], [3, 0, str_repeat('b', 64)], [3, 1020000, $sha]] as [$revision, $active, $hash]) {
            try {
                $service->transition('android', 'stable', 'activate', 1020100, $hash, $revision, $active, 'fixture');
                $this->fail('Stale or mismatched confirmation accepted');
            } catch (HttpException $exception) {
                $this->assertSame(409, $exception->getStatusCode());
                $this->assertDatabaseCount('admin_operation_audits', 3);
            }
        }
        $service->transition('android', 'stable', 'activate', 1020100, str_repeat('b', 64), 3, 1020000, 'fixture');
        $this->assertSame([1020000], array_column($service->plan('android', 'stable')['rollback_versions'], 'version_code'));
        $service->transition('android', 'stable', 'rollback', 1020000, $sha, 4, 1020100, 'fixture');
        $this->assertTrue($first->refresh()->is_active);
        $this->assertFalse($next->refresh()->is_active);
        $this->assertNotNull($next->published_at);
        $this->assertDatabaseHas('admin_operation_audits', ['action' => 'release.cli.rollback']);
        $this->assertDatabaseCount('admin_operation_audits', 5);
    }

    public function test_formal_download_accepts_only_canonical_public_ipv4(): void
    {
        $cases = json_decode(file_get_contents(dirname(__DIR__, 4).'/tools/android-release/ipv4-policy-fixtures.json'), true, flags: JSON_THROW_ON_ERROR);
        foreach ($cases['public'] as $host) {
            $this->assertTrue(ReleaseManagement::validDownloadUrl("https://$host/downloads/fixture.apk"), $host);
        }
        foreach (array_merge($cases['blocked'], $cases['malformed']) as $host) {
            $this->assertFalse(ReleaseManagement::validDownloadUrl("https://$host/downloads/fixture.apk"), $host);
        }
        foreach (['http://8.8.4.4/a.apk', 'https://8.8.4.4:8443/a.apk', 'https://8.8.4.4:443/a.apk',
            'https://user@8.8.4.4/a.apk', 'https://8.8.4.4/a.apk?x=1', 'https://8.8.4.4/a.apk#x'] as $url) {
            $this->assertFalse(ReleaseManagement::validDownloadUrl($url), $url);
        }
        $this->assertTrue(ReleaseManagement::validDownloadUrl('https://downloads.example.invalid/a.apk'));
    }

    public function test_first_activation_and_suspension_never_recommend_legacy_config(): void
    {
        config([
            'app_update.android.latest_version_name' => '9.9.9',
            'app_update.android.download_url' => 'https://downloads.example.invalid/legacy.apk',
            'app_update.android.sha256' => str_repeat('f', 64),
            'app_update.android.force_update' => true,
        ]);
        $request = '/api/v1/app/version/check?platform=android&version_name=1.0.0';
        $first = $this->record(['min_supported_version_name' => '1.0.0']);
        $service = app(ReleaseManagement::class);
        $service->stage('android', 'stable', $first, 0, 0, 'stage fixture');
        $this->getJson($request)->assertOk()->assertJsonPath('has_update', false)
            ->assertJsonPath('force_update', false)->assertJsonPath('download_url', '');
        $options = ['--action' => 'first-activate', '--version-code' => '1020000',
            '--expected-revision' => '1', '--expected-active-code' => '0', '--sha256' => $first['sha256'],
            '--reason' => 'first release fixture', '--confirm' => 'first-activate:android:stable:1020000',
            '--first-release-approval' => 'owner-fixture', '--recovery-plan' => 'recovery-fixture'];
        $this->artisan('app:release:upsert', array_replace($options, ['--confirm' => 'activate:android:stable:1020000']))
            ->assertFailed();
        $this->artisan('app:release:upsert', array_replace($options, ['--first-release-approval' => '']))
            ->assertFailed();
        $this->artisan('app:release:upsert', array_replace($options, ['--expected-revision' => '0']))
            ->assertFailed();
        $this->artisan('app:release:upsert', array_replace($options, ['--expected-active-code' => '1020000']))
            ->assertFailed();
        $this->artisan('app:release:upsert', array_replace($options, ['--sha256' => str_repeat('b', 64)]))
            ->assertFailed();
        $this->assertDatabaseCount('admin_operation_audits', 1);
        $this->artisan('app:release:upsert', $options)->assertSuccessful();
        $this->assertDatabaseHas('admin_operation_audits', ['action' => 'release.cli.first-activate']);
        $audit = \Illuminate\Support\Facades\DB::table('admin_operation_audits')->where('action', 'release.cli.first-activate')->first();
        $this->assertStringContainsString('owner-fixture', $audit->after_state);
        $this->assertStringContainsString('recovery-fixture', $audit->after_state);
        $this->getJson($request)->assertOk()->assertJsonPath('has_update', true);

        $service->transition('android', 'stable', 'suspend', 1020000, $first['sha256'], 2, 1020000, 'suspend fixture');
        $this->assertDatabaseHas('admin_operation_audits', ['action' => 'release.cli.suspend']);
        $this->getJson($request)->assertOk()->assertJsonPath('has_update', false)
            ->assertJsonPath('force_update', false)->assertJsonPath('download_url', '');
        $this->getJson($request.'&channel=internal')->assertOk()->assertJsonPath('download_url', '');
        $this->assertNotNull(AppReleaseVersion::sole()->published_at);

        $repair = $this->record(['version_name' => '10.2.1', 'version_code' => 1020100]);
        $service->stage('android', 'stable', $repair, 3, 0, 'stage fix');
        $this->artisan('app:release:upsert', array_replace($options, [
            '--version-code' => '1020100', '--expected-revision' => '4',
            '--confirm' => 'first-activate:android:stable:1020100',
        ]))->assertFailed();
        $this->assertDatabaseCount('admin_operation_audits', 4);
        $service->transition('android', 'stable', 'recover', 1020100, $repair['sha256'], 4, 0, 'publish fix');
        $this->assertDatabaseHas('admin_operation_audits', ['action' => 'release.cli.recover']);
        $this->getJson($request)->assertOk()->assertJsonPath('latest_version_name', '10.2.1');

        // A later missing active row must not reuse the previous suspension audit.
        AppReleaseVersion::query()->where('is_active', true)->update(['is_active' => false]);
        $this->assertNull($service->plan('android', 'stable')['suspended']);
    }

    public function test_regular_stable_activation_cannot_establish_first_release(): void
    {
        $service = app(ReleaseManagement::class);
        $first = $this->record();
        $service->stage('android', 'stable', $first, 0, 0, 'stage fixture');
        $this->expectException(HttpException::class);
        $service->transition('android', 'stable', 'activate', 1020000, $first['sha256'], 1, 0, 'fixture');
    }

    public function test_stable_update_omits_unsafe_historical_artifact(): void
    {
        AppReleaseVersion::create($this->record([
            'platform' => 'android', 'channel' => 'stable', 'is_active' => true,
            'download_url' => 'http://downloads.example.invalid/a.apk', 'force_update' => true,
        ]));

        $this->getJson('/api/v1/app/version/check?platform=android&version_name=10.1.0&version_code=1010000')
            ->assertOk()->assertJsonPath('has_update', false)->assertJsonPath('force_update', false)
            ->assertJsonPath('download_url', '')->assertJsonPath('sha256', '');
        $this->assertDatabaseCount('app_release_versions', 1);
    }
}
