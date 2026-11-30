<?php

namespace Tests\Concerns;

trait UsesSyntheticRegistrationAgreement
{
    private ?string $registrationManifest = null;

    protected function installRegistrationFixture(bool $includePrivacy = true, string $termsBody = 'Synthetic agreement for automated tests.'): void
    {
        if ($this->registrationManifest === null) {
            $this->registrationManifest = tempnam(sys_get_temp_dir(), 'es-agreement-');
            $this->beforeApplicationDestroyed(fn () => unlink($this->registrationManifest));
        }

        $data = [
            'approval_reference' => 'synthetic-test-only',
            'user_agreement' => ['version' => 'fixture-terms-1', 'source' => 'fixture', 'body' => $termsBody],
        ];
        if ($includePrivacy) {
            $data['privacy_policy'] = ['version' => 'fixture-privacy-1', 'source' => 'fixture', 'body' => 'Synthetic privacy document for automated tests.'];
        }
        file_put_contents($this->registrationManifest, json_encode($data, JSON_THROW_ON_ERROR));
        config(['registration.enabled' => true, 'registration.agreement_manifest' => $this->registrationManifest]);
    }

    protected function syntheticRegistrationAcceptance(): array
    {
        $this->installRegistrationFixture();
        $revision = $this->getJson('/api/v1/auth/registration-agreement')->assertOk()->json('revision');

        return ['agreement_accepted' => true, 'agreement_revision' => $revision];
    }
}
