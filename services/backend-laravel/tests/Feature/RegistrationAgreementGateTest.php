<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\Concerns\UsesSyntheticRegistrationAgreement;
use Tests\TestCase;

final class RegistrationAgreementGateTest extends TestCase
{
    use RefreshDatabase;
    use UsesSyntheticRegistrationAgreement;

    public function test_unverified_agreement_blocks_registration_even_if_the_client_claims_acceptance(): void
    {
        $phone = '19900118001';
        $this->postJson('/api/v1/auth/register', [
            'phone' => $phone,
            'password' => 'FictionalExample9',
            'agreement_accepted' => true,
            'agreement_version' => 'unverified',
        ])->assertForbidden()
            ->assertJsonPath('code', 'REGISTRATION_AGREEMENT_UNAVAILABLE')
            ->assertJsonMissingPath('access_token')
            ->assertJsonMissingPath('refresh_token');

        $this->assertDatabaseMissing('users', ['phone' => $phone]);
    }

    public function test_disabled_or_incomplete_documents_expose_no_registration_form(): void
    {
        $this->installRegistrationFixture();
        config(['registration.enabled' => false]);
        $this->getJson('/api/v1/auth/registration-agreement')->assertOk()
            ->assertExactJson(['available' => false]);

        config(['registration.enabled' => true]);
        $this->installRegistrationFixture(includePrivacy: false);
        $this->getJson('/api/v1/auth/registration-agreement')->assertOk()
            ->assertExactJson(['available' => false]);
        $this->postJson('/api/v1/auth/register', $this->credentials())->assertForbidden();
        $this->assertDatabaseMissing('users', ['phone' => $this->credentials()['phone']]);
    }

    public function test_acceptance_must_match_the_exact_current_documents(): void
    {
        $this->installRegistrationFixture();
        $response = $this->getJson('/api/v1/auth/registration-agreement')->assertOk()
            ->assertHeader('Cache-Control', 'no-store, private')
            ->assertJsonPath('available', true)
            ->assertJsonPath('user_agreement.version', 'fixture-terms-1')
            ->assertJsonPath('privacy_policy.body', 'Synthetic privacy document for automated tests.');
        $revision = $response->json('revision');
        $this->postJson('/api/v1/auth/register', $this->credentials())->assertUnprocessable()
            ->assertJsonPath('code', 'REGISTRATION_AGREEMENT_ACCEPTANCE_REQUIRED');

        $this->installRegistrationFixture(termsBody: 'Updated synthetic agreement with the same version label.');
        $this->postJson('/api/v1/auth/register', $this->credentials() + [
            'agreement_accepted' => true, 'agreement_revision' => $revision,
        ])->assertConflict()->assertJsonPath('code', 'REGISTRATION_AGREEMENT_CHANGED');
        $this->assertDatabaseMissing('users', ['phone' => $this->credentials()['phone']]);
    }

    public function test_valid_registration_records_acceptance_with_the_account(): void
    {
        $acceptance = $this->syntheticRegistrationAcceptance();
        $payload = $this->credentials() + $acceptance;
        $registered = $this->postJson('/api/v1/auth/register', $payload + [
            'birthday' => '2000-01-01', 'realname_verified' => true,
        ])->assertCreated()->assertJsonStructure(['access_token', 'refresh_token', 'session_id'])
            ->assertJsonPath('session_retention', null)
            ->assertJsonPath('user.birthday', null)
            ->assertJsonPath('user.realname_verified', false);
        $this->assertDatabaseHas('registration_agreement_acceptances', [
            'user_id' => $registered->json('user.id'), 'agreement_sha256' => $acceptance['agreement_revision'],
            'user_agreement_version' => 'fixture-terms-1', 'privacy_policy_version' => 'fixture-privacy-1',
        ]);
        $this->assertDatabaseHas('device_sessions', ['id' => $registered->json('session_id'), 'trusted_login_at' => null]);
        $this->getJson('/api/v1/account/identity', ['Authorization' => 'Bearer '.$registered->json('access_token')])->assertOk();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable();
        $this->assertDatabaseCount('registration_agreement_acceptances', 1);
        $this->postJson('/api/v1/auth/login', $this->credentials())->assertOk()
            ->assertJsonPath('session_retention.device_id', $this->credentials()['device_id']);
    }

    public function test_acceptance_write_failure_rolls_back_the_account(): void
    {
        $acceptance = $this->syntheticRegistrationAcceptance();
        DB::unprepared("CREATE TRIGGER reject_registration_acceptance BEFORE INSERT ON registration_agreement_acceptances BEGIN SELECT RAISE(ABORT, 'synthetic write failure'); END");
        try {
            $this->postJson('/api/v1/auth/register', $this->credentials() + $acceptance)
                ->assertServerError()->assertJsonMissingPath('access_token');
            $this->assertDatabaseMissing('users', ['phone' => $this->credentials()['phone']]);
        } finally {
            DB::unprepared('DROP TRIGGER IF EXISTS reject_registration_acceptance');
        }
    }

    private function credentials(): array
    {
        return ['phone' => '19900118002', 'password' => 'FictionalExample9', 'device_id' => 'fixture-device-id'];
    }

}
