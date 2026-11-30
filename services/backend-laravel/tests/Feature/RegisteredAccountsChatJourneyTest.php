<?php

namespace Tests\Feature;

use App\Services\ChatWebsocketAuthorizationService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\Concerns\UsesSyntheticRegistrationAgreement;
use Tests\TestCase;

final class RegisteredAccountsChatJourneyTest extends TestCase
{
    use RefreshDatabase;
    use UsesSyntheticRegistrationAgreement;

    public function test_two_registered_accounts_become_friends_and_chat_only_after_bilateral_consent(): void
    {
        $this->app->instance('env', 'production');
        config(['restoration.production_chat_accounts' => '']);
        $acceptance = $this->syntheticRegistrationAcceptance();
        $a = $this->registerAccount('19900118011', 'development-sender-a', $acceptance);
        $b = $this->registerAccount('19900118012', 'development-sender-b', $acceptance);
        $this->assertDatabaseCount('registration_agreement_acceptances', 2);

        $this->readAs($a, "/messages?peer_id={$b['id']}")->assertNotFound();
        config(['restoration.production_chat_accounts' => $a['id'].','.$b['id']]);

        $this->writeAs($b, '/social/preferences', ['requests_enabled' => true])->assertOk();
        $invite = $this->writeAs($b, '/social/invites', ['purpose' => 'friendship'])->assertCreated()->json('token');
        $friendship = $this->writeAs($a, '/social/requests', [
            'purpose' => 'friendship', 'invitation_token' => $invite, 'idempotency_key' => 'development-friend-request',
        ])->assertCreated()->assertJsonPath('state', 'PENDING')->json('id');
        $this->writeAs($a, "/social/requests/$friendship/accept")->assertNotFound();
        $this->writeAs($b, "/social/requests/$friendship/accept")->assertOk()->assertJsonPath('state', 'ACCEPTED');
        $this->readAs($a, '/social')->assertOk()->assertJsonPath('friends.0.peer_id', $b['id']);
        $this->readAs($b, '/social')->assertOk()->assertJsonPath('friends.0.peer_id', $a['id']);

        $messages = "/messages?peer_id={$b['id']}";
        $this->readAs($a, $messages)->assertNotFound();
        $connection = $this->writeAs($a, "/connections/{$b['id']}/connection", [
            'action' => 'request', 'expected_revision' => 0,
        ])->assertOk()->json('connection.id');
        $this->writeAs($b, "/connections/{$a['id']}/connection", [
            'action' => 'accept', 'expected_revision' => 1, 'expected_connection_id' => $connection,
        ])->assertOk()->assertJsonPath('gates.live_read_allowed', false);
        $this->writeAs($a, "/connections/{$b['id']}/consent", [
            'action' => 'request', 'expected_revision' => 0, 'expected_connection_id' => $connection,
        ])->assertOk()->assertJsonPath('gates.live_read_allowed', false);
        $auth = app(ChatWebsocketAuthorizationService::class);
        $this->assertNull($auth->authorize('Bearer '.$a['token'], $a['id'], $b['id']));

        $permission = $this->writeAs($b, "/connections/{$a['id']}/consent", [
            'action' => 'accept', 'expected_revision' => 1, 'expected_connection_id' => $connection,
        ])->assertOk()->assertJsonPath('gates.live_read_allowed', true)->json();

        $this->assertDatabaseCount('conversations', 0);
        $this->assertSame($permission['room_key'], $auth->authorize('Bearer '.$a['token'], $a['id'], $b['id'])['room_key'] ?? null);
        $this->assertSame($permission['room_key'], $auth->authorize('Bearer '.$b['token'], $b['id'], $a['id'])['room_key'] ?? null);
        $this->assertDatabaseCount('conversations', 0);
        config(['restoration.production_chat_accounts' => (string) $a['id']]);
        $this->assertNull($auth->authorize('Bearer '.$a['token'], $a['id'], $b['id']));
        config(['restoration.production_chat_accounts' => $a['id'].','.$b['id']]);

        $this->writeAs($a, '/messages', ['receiver_id' => $b['id'], 'content' => 'Development message A'])->assertOk();
        $this->writeAs($b, '/messages', ['receiver_id' => $a['id'], 'content' => 'Development message B'])->assertOk();
        $this->assertDatabaseCount('conversations', 1);
        $this->readAs($a, $messages)->assertOk()->assertJsonFragment(['content' => 'Development message B']);
        $this->readAs($b, "/messages?peer_id={$a['id']}")->assertOk()->assertJsonFragment(['content' => 'Development message A']);
        $this->assertSame($permission['room_key'], $auth->authorize('Bearer '.$a['token'], $a['id'], $b['id'])['room_key'] ?? null);
        $this->assertSame($permission['room_key'], $auth->authorize('Bearer '.$b['token'], $b['id'], $a['id'])['room_key'] ?? null);

        $this->writeAs($a, "/connections/{$b['id']}/consent", [
            'action' => 'revoke', 'expected_revision' => 2, 'expected_connection_id' => $connection,
            'expected_consent_id' => $permission['consent']['id'],
        ])->assertOk()->assertJsonPath('gates.live_read_allowed', false);
        $this->readAs($a, $messages)->assertNotFound();
        $this->writeAs($b, '/messages', ['receiver_id' => $a['id'], 'content' => 'Revoked message'])->assertNotFound();
        $this->assertNull($auth->authorize('Bearer '.$b['token'], $b['id'], $a['id']));
        $this->assertDatabaseCount('chat_messages', 2);
    }

    private function registerAccount(string $phone, string $device, array $acceptance): array
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'phone' => $phone, 'password' => 'SyntheticFixture81', 'device_id' => $device,
        ] + $acceptance)->assertCreated()->assertJsonPath('session_retention', null);

        return ['id' => $response->json('user.id'), 'token' => $response->json('access_token')];
    }

    private function writeAs(array $account, string $path, array $data = []): TestResponse
    {
        $this->app['auth']->forgetGuards();

        return $this->postJson('/api/v1'.$path, $data, ['Authorization' => 'Bearer '.$account['token']]);
    }

    private function readAs(array $account, string $path): TestResponse
    {
        $this->app['auth']->forgetGuards();

        return $this->getJson('/api/v1'.$path, ['Authorization' => 'Bearer '.$account['token']]);
    }
}
