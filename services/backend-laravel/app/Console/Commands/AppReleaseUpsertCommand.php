<?php

namespace App\Console\Commands;

use App\Services\Admin\ReleaseManagement;
use Illuminate\Console\Command;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpException;

final class AppReleaseUpsertCommand extends Command
{
    protected $signature = 'app:release:upsert
        {--action=plan : plan, stage, first-activate, activate, rollback, suspend or recover}
        {--platform=android : Android or iOS}
        {--channel=stable : Release channel}
        {--version-name= : Version name for staging or a proposed plan}
        {--version-code= : Version code for this action}
        {--min-supported-version-name= : Minimum version for staging}
        {--download-url= : Immutable HTTPS artifact for staging}
        {--changelog= : Release notes}
        {--changelog-b64= : UTF-8 release notes encoded as Base64}
        {--sha256= : Verified artifact SHA-256}
        {--force-update= : Explicit 0 or 1 for staging}
        {--expected-revision= : Revision from the channel plan}
        {--expected-active-code= : Current version code, 0 for no active DB record}
        {--reason= : Operation reason and operator reference for the audit}
        {--confirm= : Exact action:platform:channel:version-code}
        {--first-release-approval= : Owner approval reference for the one-time first activation}
        {--recovery-plan= : Approved restoration plan reference for first activation}';

    protected $description = 'Plan or explicitly stage, activate or restore app release metadata.';

    public function handle(ReleaseManagement $service): int
    {
        try {
            $action = (string) $this->option('action');
            $platform = (string) $this->option('platform');
            $channel = (string) $this->option('channel');
            $options = ['version-name', 'version-code', 'min-supported-version-name', 'download-url',
                'sha256', 'changelog', 'changelog-b64', 'force-update'];
            $provided = array_filter($options, fn ($option) => $this->option($option) !== null);
            $firstApproval = $this->option('first-release-approval');
            $recoveryPlan = $this->option('recovery-plan');
            if ($action !== 'first-activate' && ($firstApproval !== null || $recoveryPlan !== null)) {
                throw ValidationException::withMessages(['action' => 'First-release references apply only to first-activate.']);
            }
            if ($action === 'plan') {
                $plan = $service->plan($platform, $channel, $provided ? $this->metadata() : null);
                $this->line(json_encode($plan, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE));

                return self::SUCCESS;
            }
            if (! in_array($action, ['stage', 'first-activate', 'activate', 'rollback', 'suspend', 'recover'], true)) {
                throw ValidationException::withMessages(['action' => 'Unknown release action.']);
            }
            $versionCode = $this->intOption('version-code', 1);
            $revision = $this->intOption('expected-revision', 0);
            $activeCode = $this->intOption('expected-active-code', 0);
            if ($this->option('confirm') !== "$action:$platform:$channel:$versionCode") {
                throw ValidationException::withMessages(['confirm' => 'The operation requires exact explicit confirmation.']);
            }
            $reason = (string) $this->option('reason');
            if ($action !== 'stage' && array_diff($provided, ['version-code', 'sha256'])) {
                throw ValidationException::withMessages(['action' => 'Activation and rollback use frozen metadata.']);
            }
            $result = $action === 'stage'
                ? $service->stage($platform, $channel, $this->metadata(), $revision, $activeCode, $reason)
                : $service->transition($platform, $channel, $action, $versionCode,
                    (string) $this->option('sha256'), $revision, $activeCode, $reason, $firstApproval, $recoveryPlan);
            $this->line(json_encode(['action' => $action, 'version_code' => $result->version_code,
                'active' => $result->is_active, 'revision' => $revision + 1], JSON_THROW_ON_ERROR));

            return self::SUCCESS;
        } catch (ValidationException $exception) {
            foreach ($exception->errors() as $messages) {
                foreach ($messages as $message) {
                    $this->error($message);
                }
            }
        } catch (HttpException $exception) {
            $this->error($exception->getMessage());
        }

        return self::FAILURE;
    }

    private function intOption(string $name, int $minimum): int
    {
        $raw = $this->option($name);
        if (! is_string($raw) || ! preg_match('/\A(?:0|[1-9][0-9]{0,9})\z/D', $raw)
            || (int) $raw < $minimum || (int) $raw > 2147483647) {
            throw ValidationException::withMessages([$name => "Invalid --$name."]);
        }

        return (int) $raw;
    }

    private function metadata(): array
    {
        $changelog = $this->option('changelog') ?? '';
        $encoded = $this->option('changelog-b64');
        if ($encoded !== null) {
            $changelog = base64_decode($encoded, true);
            if ($changelog === false || ! mb_check_encoding($changelog, 'UTF-8')
                || $this->option('changelog') !== null) {
                throw ValidationException::withMessages(['changelog' => 'Provide one valid UTF-8 changelog.']);
            }
        }
        $force = $this->option('force-update');
        if (! in_array($force, ['0', '1'], true)) {
            throw ValidationException::withMessages(['force-update' => 'Explicitly specify --force-update=0 or 1.']);
        }

        return [
            'version_name' => (string) $this->option('version-name'),
            'version_code' => $this->intOption('version-code', 1),
            'min_supported_version_name' => (string) $this->option('min-supported-version-name'),
            'download_url' => (string) $this->option('download-url'),
            'changelog' => $changelog,
            'sha256' => (string) $this->option('sha256'),
            'force_update' => $force === '1',
        ];
    }
}
