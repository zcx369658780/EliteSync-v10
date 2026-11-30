<?php

namespace App\Services\Accounts;

final class RegistrationAgreement
{
    public function current(): ?array
    {
        $path = config('registration.agreement_manifest');
        if (! config('registration.enabled') || ! is_string($path) || ! is_file($path)) {
            return null;
        }

        $maximumBytes = 512 * 1024;
        $raw = @file_get_contents($path, length: $maximumBytes + 1);
        if ($raw === false || strlen($raw) > $maximumBytes) {
            return null;
        }

        $manifest = json_decode($raw, true, 8);
        if (! is_array($manifest) || ! $this->hasText($manifest['approval_reference'] ?? null)) {
            return null;
        }

        $terms = $this->document($manifest['user_agreement'] ?? null);
        $privacy = $this->document($manifest['privacy_policy'] ?? null);
        if ($terms === null || $privacy === null) {
            return null;
        }

        return [
            'revision' => hash('sha256', json_encode([
                $manifest['approval_reference'], $terms, $privacy,
            ], JSON_THROW_ON_ERROR)),
            'user_agreement' => ['version' => $terms['version'], 'body' => $terms['body']],
            'privacy_policy' => ['version' => $privacy['version'], 'body' => $privacy['body']],
        ];
    }

    private function document(mixed $data): ?array
    {
        if (! is_array($data) || ! $this->hasText($data['source'] ?? null)
            || ! $this->hasText($data['body'] ?? null)
            || ! is_string($data['version'] ?? null)
            || ! preg_match('/\A[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}\z/', $data['version'])) {
            return null;
        }

        return ['version' => $data['version'], 'source' => $data['source'], 'body' => $data['body']];
    }

    private function hasText(mixed $value): bool
    {
        return is_string($value) && trim($value) !== '';
    }
}
