<?php

namespace App\Services;

use App\Models\User;
use DateTimeImmutable;
use DateTimeZone;
use Illuminate\Database\Query\Builder;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;

/** Restricted Staging qualification. A grant supplies no Connection or consent. */
final class StagingSyntheticConnectionScope
{
    private const COMMUNICATION_QA = 'elitesync-swas-communication-qa';

    private const TARGETS = [
        'elitesync-restricted-scope-local' => [
            'origin' => 'https://scope-stage.elitesync.invalid',
            'schema' => 'elitesync_v2_scope_local',
            'server_id' => 2621135,
            'batch' => 'restricted-remote-qa',
            'db_user' => 'elitesync_scope_app',
        ],
        self::COMMUNICATION_QA => [
            'origin' => 'https://127.0.0.1:18454',
            'schema' => 'elitesync_swas_communication_qa',
            'server_id' => 2621154,
            'batch' => 'swas-communication-qa',
            'db_user' => 'elitesync_communication_qa',
        ],
    ];

    public function targetsRuntime(): bool
    {
        return $this->target() !== null;
    }

    public function privateImagesEnabled(): bool
    {
        return config('staging_connection.instance') === self::COMMUNICATION_QA && $this->enabled();
    }

    private function target(): ?array
    {
        $instance = config('staging_connection.instance');

        return app()->environment('staging') && is_string($instance)
            ? (self::TARGETS[$instance] ?? null)
            : null;
    }

    public function allowsActor(int $actor): bool
    {
        if (! $this->enabled()) {
            return false;
        }

        $pairs = $this->activeGrants()->where(fn ($query) => $query->where('user_a', $actor)->orWhere('user_b', $actor))
            ->get(['user_a', 'user_b']);

        return $pairs->contains(fn ($row) => $this->eligible((int) $row->user_a, (int) $row->user_b));
    }

    public function allowsPair(int $a, int $b): bool
    {
        if ($a === $b || ! $this->enabled() || ! $this->eligible($a, $b, DB::transactionLevel() > 0)) {
            return false;
        }

        return $this->activeGrants()->where('user_a', min($a, $b))->where('user_b', max($a, $b))
            ->when(DB::transactionLevel() > 0, fn ($query) => $query->lockForUpdate())->first(['id']) !== null;
    }

    public function change(string $action, array $manifest): bool
    {
        if (! app()->runningInConsole() || ! in_array($action, ['grant', 'revoke'], true)
            || ! $this->manifestMatches($manifest, $action) || ! $this->enabled()) {
            return false;
        }

        $now = now('UTC');
        $expires = null;
        if ($action === 'grant') {
            $raw = $manifest['expires_at'];
            $expires = is_string($raw) && strlen($raw) === 20
                ? DateTimeImmutable::createFromFormat('!Y-m-d\TH:i:s\Z', $raw, new DateTimeZone('UTC')) : false;
            if (! $expires || $expires->format('Y-m-d\TH:i:s\Z') !== $raw
                || $expires <= $now || $expires > $now->copy()->addHours(24)) {
                return false;
            }
        }

        return DB::transaction(function () use ($action, $manifest, $now, $expires) {
            $a = min($manifest['a'], $manifest['b']);
            $b = max($manifest['a'], $manifest['b']);
            User::query()->whereKey([$a, $b])->orderBy('id')->lockForUpdate()->get(['id']);
            $pair = DB::table('staging_connection_grants')->where('user_a', $a)->where('user_b', $b);
            if ($action === 'revoke') {
                return $pair->whereNull('revoked_at')->update([
                    'revoked_at' => $now,
                    'revocation' => $manifest['ticket'],
                ]) === 1;
            }
            if (! $this->eligible($a, $b, true) || $pair->first(['id']) !== null) {
                return false;
            }

            return DB::table('staging_connection_grants')->insert([
                'user_a' => $a,
                'user_b' => $b,
                'approval' => $manifest['ticket'],
                'granted_at' => $now,
                'expires_at' => $expires,
            ]);
        });
    }

    private function enabled(): bool
    {
        $hash = config('staging_connection.marker_sha256');
        $target = $this->target();
        if ($target === null || config('staging_connection.enabled') !== true
            || config('app.url') !== $target['origin'] || ! is_string($hash) || ! preg_match('/\A[a-f0-9]{64}\z/', $hash)) {
            return false;
        }

        try {
            $db = DB::connection();
            if ($db->getDriverName() !== 'mariadb' || $db->getDatabaseName() !== $target['schema']
                || $db->getConfig('username') !== $target['db_user'] || $db->getConfig('host') !== 'scope-db'
                || (int) $db->getConfig('port') !== 3306 || $db->getConfig('url') || $db->getConfig('unix_socket')
                || $db->getConfig('read') || $db->getConfig('write')) {
                return false;
            }
            $identity = $db->selectOne(
                "SELECT DATABASE() AS db_name, @@server_id AS server_id, VERSION() AS db_version, SUBSTRING_INDEX(CURRENT_USER(), '@', 1) AS db_user",
                [], false
            );
            if (! $identity || $identity->db_name !== $target['schema'] || $identity->db_user !== $target['db_user']
                || (int) $identity->server_id !== $target['server_id'] || ! preg_match('/\A10\.11\..*MariaDB/i', $identity->db_version)) {
                return false;
            }
            $marker = $db->table('staging_connection_instance')->where('id', 1)->useWritePdo()->value('marker');

            return is_string($marker) && preg_match('/\A[a-f0-9]{64}\z/', $marker)
                && hash_equals($hash, hash('sha256', $marker));
        } catch (QueryException) {
            return false;
        }
    }

    private function eligible(int $a, int $b, bool $lock = false): bool
    {
        return User::query()->whereKey([$a, $b])->where('is_synthetic', true)->where('account_type', 'test')
            ->where('synthetic_batch', $this->target()['batch'])->where('role', 'user')->where('disabled', false)
            ->where('account_status', 'active')->orderBy('id')
            ->when($lock, fn ($query) => $query->lockForUpdate())->get(['id'])->count() === 2;
    }

    private function activeGrants(): Builder
    {
        return DB::table('staging_connection_grants')->whereNull('revoked_at')->where('expires_at', '>', now('UTC'));
    }

    private function manifestMatches(array $data, string $action): bool
    {
        $target = $this->target();
        if ($target === null) {
            return false;
        }
        $identity = ['target' => config('staging_connection.instance'), 'schema' => $target['schema'],
            'server_id' => $target['server_id'], 'origin' => $target['origin'], 'batch' => $target['batch']];
        $expectedKeys = [...array_keys($identity), 'a', 'b', 'ticket'];
        if ($action === 'grant') {
            $expectedKeys[] = 'expires_at';
        }
        if (count($data) !== count($expectedKeys) || array_diff($expectedKeys, array_keys($data))) {
            return false;
        }
        foreach ($identity as $key => $value) {
            if ($data[$key] !== $value) {
                return false;
            }
        }

        return is_int($data['a']) && is_int($data['b']) && $data['a'] > 0 && $data['b'] > 0 && $data['a'] !== $data['b']
            && is_string($data['ticket']) && preg_match('/\A[A-Z][A-Z0-9-]{2,63}\z/', $data['ticket']) === 1;
    }
}
