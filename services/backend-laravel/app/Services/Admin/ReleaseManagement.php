<?php

namespace App\Services\Admin;

use App\Models\AppReleaseVersion;
use App\Models\User;
use App\Services\Accounts\AdminAccess;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

final class ReleaseManagement
{
    public const KEY = 'releases:android:development';

    private const VERSION = '/\A(\d+)\.(\d+)\.(\d+)([a-z]*)\z/iD';

    public function revision(): int
    {
        return (int) (DB::table('admin_versions')->where('key', self::KEY)->value('revision') ?? 0);
    }

    public function web(int $actor, array $input): AppReleaseVersion
    {
        abort_unless(app(AdminAccess::class)->allows(User::find($actor)), 403);
        $data = Validator::make($input, [
            'action' => 'required|in:upsert,activate,deactivate',
            'id' => 'nullable|integer|min:1',
            'expected_revision' => 'required|integer|min:0',
            'confirm' => 'required|accepted',
            'reason' => 'required|string|max:500',
        ])->validate();
        if ($data['action'] !== 'upsert' && empty($data['id'])) {
            throw ValidationException::withMessages(['id' => '请选择发布记录。']);
        }
        $attributes = $data['action'] === 'upsert' ? $this->validateMetadata($input, true) : [];

        return $this->write('android', 'development', $data['action'], $data['id'] ?? null,
            $attributes, $actor, $this->reason($data['reason']), (int) $data['expected_revision']);
    }

    public static function allowsLocalDownload(string $platform, string $channel): bool
    {
        return $platform === 'android' && $channel === 'development';
    }

    public static function validDownloadUrl(string $url, bool $allowLocal = false): bool
    {
        if (! filter_var($url, FILTER_VALIDATE_URL) || preg_match('/[\\\\\x00-\x20\x7f]/', $url)) {
            return false;
        }
        $parts = parse_url($url);
        $scheme = strtolower($parts['scheme'] ?? '');
        $host = strtolower($parts['host'] ?? '');
        if ($host === '' || isset($parts['user']) || isset($parts['pass']) || isset($parts['fragment'])) {
            return false;
        }
        if ($allowLocal && $scheme === 'http' && in_array($host, ['localhost', '127.0.0.1'], true)) {
            return ($parts['port'] ?? 80) === 8000;
        }
        if ($scheme !== 'https') {
            return false;
        }

        if ($allowLocal) {
            return true;
        }
        if (isset($parts['query']) || ($parts['port'] ?? 443) !== 443) {
            return false;
        }
        if (self::isPublicIpv4($host)) {
            return ! isset($parts['port'])
                && preg_match('/\Ahttps:\/\/'.preg_quote($host, '/').'(?=\/|\z)/D', $url) === 1;
        }

        return strlen($host) <= 253
            && preg_match('/\A(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}\z/D', $host)
            && ! preg_match('/\.(?:localhost|local|internal)\z/D', $host);
    }

    private static function isPublicIpv4(string $host): bool
    {
        $octet = '(?:0|[1-9][0-9]{0,2})';
        if (! preg_match('/\A'.$octet.'(?:\.'.$octet.'){3}\z/D', $host)) {
            return false;
        }
        [$a, $b, $c, $d] = array_map('intval', explode('.', $host));

        return max($a, $b, $c, $d) <= 255
            && ! in_array($a, [0, 10, 127], true) && $a < 224
            && ! ($a === 100 && $b >= 64 && $b <= 127)
            && ! ($a === 169 && $b === 254)
            && ! ($a === 172 && $b >= 16 && $b <= 31)
            && ! ($a === 192 && $b === 168)
            && ! ($a === 198 && ($b === 18 || $b === 19))
            && ! in_array("$a.$b.$c", [
                '192.0.0', '192.0.2', '192.31.196', '192.52.193',
                '192.88.99', '192.175.48', '198.51.100', '203.0.113',
            ], true);
    }

    public static function validSha256(string $value): bool
    {
        return preg_match('/\A[a-f0-9]{64}\z/iD', $value) === 1;
    }

    public function plan(string $platform, string $channel, ?array $proposed = null): array
    {
        $this->validateScope($platform, $channel);
        $revision = (int) (DB::table('admin_versions')->where('key', $this->key($platform, $channel))->value('revision') ?? 0);
        $releases = $this->query($platform, $channel)->orderByDesc('version_code')->get();
        $active = $this->active($releases);
        $lastPublished = $releases->first(fn ($row) => $row->published_at !== null);
        $suspended = $active === null && $platform === 'android' && $channel === 'stable'
            ? $this->suspendedRelease($releases) : null;
        $attributes = $proposed === null ? null
            : $this->validateMetadata($proposed, self::allowsLocalDownload($platform, $channel));
        if ($attributes !== null) {
            $this->assertUnique($releases, $attributes);
            $this->assertNewer($active, $attributes);
        }

        return [
            'platform' => $platform,
            'channel' => $channel,
            'revision' => $revision,
            'active' => $active === null ? null : $this->snapshot($active),
            'last_published' => $lastPublished === null ? null : $this->snapshot($lastPublished),
            'first_activation_recorded' => $platform === 'android' && $channel === 'stable'
                && $this->firstActivationRecorded(),
            'suspended' => $suspended === null ? null : $this->snapshot($suspended),
            'proposed_version_code' => $attributes === null ? null : (int) $attributes['version_code'],
            'referenced_filenames' => $this->referencedFilenames(),
            'staged_versions' => $releases->filter(fn ($row) => ! $row->is_active && $row->published_at === null)
                ->map(fn ($row) => $this->snapshot($row))->values()->all(),
            'rollback_versions' => $releases->filter(fn ($row) => ! $row->is_active && $row->published_at !== null
                && self::validDownloadUrl($row->download_url, self::allowsLocalDownload($platform, $channel))
                && self::validSha256((string) $row->sha256))
                ->map(fn ($row) => $this->snapshot($row))->values()->all(),
        ];
    }

    /** Conservative, channel-independent retention for the detached APK store. */
    private function referencedFilenames(): array
    {
        $urls = AppReleaseVersion::query()->distinct()->pluck('download_url')
            ->push(config('app_update.android.download_url'), config('app_update.ios.download_url'));

        return $urls->map(fn ($url) => rawurldecode(basename((string) parse_url((string) $url, PHP_URL_PATH))))
            ->filter(fn ($name) => preg_match('/\A[A-Za-z0-9._-]+\.apk\z/iD', $name))
            ->unique()->sort()->values()->all();
    }

    public function stage(string $platform, string $channel, array $input, int $revision, int $activeCode,
        string $reason): AppReleaseVersion
    {
        $this->validateScope($platform, $channel);
        $attributes = $this->validateMetadata($input, self::allowsLocalDownload($platform, $channel));

        return $this->write($platform, $channel, 'stage', null, $attributes, null, $this->reason($reason),
            $revision, $activeCode);
    }

    public function transition(string $platform, string $channel, string $action, int $targetCode, string $sha256,
        int $revision, int $activeCode, string $reason, ?string $firstApproval = null,
        ?string $recoveryPlan = null): AppReleaseVersion
    {
        $this->validateScope($platform, $channel);
        $stableAndroid = $platform === 'android' && $channel === 'stable';
        $actions = $stableAndroid ? ['activate', 'rollback', 'first-activate', 'suspend', 'recover'] : ['activate', 'rollback'];
        if (! in_array($action, $actions, true) || $targetCode < 1 || ! self::validSha256($sha256)) {
            throw ValidationException::withMessages(['target' => '请选择有效发布操作及目标版本号和 SHA-256。']);
        }

        $approval = [];
        if ($action === 'first-activate') {
            $approval = Validator::make(['owner_approval' => $firstApproval, 'recovery_plan' => $recoveryPlan], [
                'owner_approval' => ['required', 'regex:/\A[A-Za-z0-9][A-Za-z0-9._:\/-]{0,127}\z/D'],
                'recovery_plan' => ['required', 'regex:/\A[A-Za-z0-9][A-Za-z0-9._:\/-]{0,127}\z/D'],
            ])->validate();
        } elseif ($firstApproval !== null || $recoveryPlan !== null) {
            throw ValidationException::withMessages(['action' => '首发批准仅用于首次激活。']);
        }

        return $this->write($platform, $channel, $action, null, [], null, $this->reason($reason),
            $revision, $activeCode, $targetCode, strtoupper($sha256), $approval);
    }

    private function validateScope(string $platform, string $channel): void
    {
        Validator::make(compact('platform', 'channel'), [
            'platform' => 'required|in:android,ios',
            'channel' => ['required', 'regex:/\A[a-z][a-z0-9-]{0,31}\z/D'],
        ])->validate();
    }

    private function reason(string $value): string
    {
        $value = trim($value);
        Validator::make(['reason' => $value], ['reason' => 'required|string|max:500'])->validate();

        return $value;
    }

    private function validateMetadata(array $input, bool $allowLocal): array
    {
        $data = Validator::make($input, [
            'version_name' => ['required', 'string', 'max:32', 'regex:'.self::VERSION],
            'version_code' => 'required|integer|min:1|max:2147483647',
            'min_supported_version_name' => ['required', 'string', 'max:32', 'regex:'.self::VERSION],
            'download_url' => 'required|string|max:512',
            'sha256' => 'required|string|size:64',
            'changelog' => 'nullable|string|max:20000',
            'force_update' => 'sometimes|boolean',
        ])->validate();
        if (! self::validDownloadUrl($data['download_url'], $allowLocal)) {
            throw ValidationException::withMessages(['download_url' => '下载地址须为 HTTPS，只有 Android 开发渠道可使用具名本地 HTTP。']);
        }
        if (! self::validSha256($data['sha256'])) {
            throw ValidationException::withMessages(['sha256' => 'SHA-256 必须为 64 位十六进制值。']);
        }
        if ($this->compare($data['min_supported_version_name'], $data['version_name']) > 0) {
            throw ValidationException::withMessages(['min_supported_version_name' => '最低支持版本不能高于发布版本。']);
        }
        $data['version_code'] = (int) $data['version_code'];
        $data['sha256'] = strtoupper($data['sha256']);
        $data['changelog'] = (string) ($data['changelog'] ?? '');
        $data['force_update'] = (bool) ($data['force_update'] ?? false);

        return $data;
    }

    private function compare(string $a, string $b): int
    {
        preg_match(self::VERSION, $a, $left);
        preg_match(self::VERSION, $b, $right);
        for ($i = 1; $i <= 3; $i++) {
            $order = strcmp(str_pad($left[$i], 32, '0', STR_PAD_LEFT), str_pad($right[$i], 32, '0', STR_PAD_LEFT));
            if ($order !== 0) {
                return $order;
            }
        }

        return strlen($left[4]) <=> strlen($right[4]) ?: strcasecmp($left[4], $right[4]);
    }

    private function assertUnique(Collection $rows, array $attributes, ?int $except = null, bool $checkName = true): void
    {
        foreach ($rows as $row) {
            if ($row->id === $except) {
                continue;
            }
            if ($row->version_code === $attributes['version_code']
                || ($checkName && preg_match(self::VERSION, $row->version_name)
                    && $this->compare($row->version_name, $attributes['version_name']) === 0)) {
                throw ValidationException::withMessages(['version_code' => '该渠道已存在相同版本号或版本名。']);
            }
        }
    }

    private function assertNewer(?AppReleaseVersion $active, array $attributes): void
    {
        if ($active !== null && ($attributes['version_code'] <= $active->version_code
            || (preg_match(self::VERSION, $active->version_name)
                && $this->compare($attributes['version_name'], $active->version_name) <= 0))) {
            throw ValidationException::withMessages(['version_code' => '新发布的版本号和版本名须高于当前活动版本。']);
        }
    }

    private function active(Collection $rows): ?AppReleaseVersion
    {
        $active = $rows->where('is_active', true);
        abort_if($active->count() > 1, 409, '当前渠道有多条活动记录，请先核对发布历史。');

        return $active->first();
    }

    private function firstActivationRecorded(): bool
    {
        return DB::table('admin_operation_audits')->where('action', 'release.cli.first-activate')->exists();
    }

    private function suspendedRelease(Collection $rows): ?AppReleaseVersion
    {
        $published = $rows->filter(fn ($row) => $row->published_at !== null)->keyBy('id');
        $lastTransition = DB::table('admin_operation_audits')
            ->whereIn('action', ['release.cli.first-activate', 'release.cli.activate', 'release.cli.rollback',
                'release.cli.suspend', 'release.cli.recover'])
            ->where('target_type', 'app_release')
            ->whereIn('target_id', $published->keys()->map(fn ($key) => (string) $key)->all())
            ->latest('id')->first(['action', 'target_id']);

        return $lastTransition?->action === 'release.cli.suspend'
            ? $published->get((int) $lastTransition->target_id) : null;
    }

    private function key(string $platform, string $channel): string
    {
        return 'releases:'.$platform.':'.$channel;
    }

    private function query(string $platform, string $channel): Builder
    {
        return AppReleaseVersion::query()->where('platform', $platform)->where('channel', $channel);
    }

    private function write(string $platform, string $channel, string $action, ?int $id, array $attributes,
        ?int $actor, string $reason, int $expected, ?int $activeCode = null, ?int $targetCode = null,
        ?string $expectedSha = null, array $approval = []): AppReleaseVersion
    {
        return DB::transaction(function () use ($platform, $channel, $action, $id, $attributes, $actor,
            $reason, $expected, $activeCode, $targetCode, $expectedSha, $approval) {
            $key = $this->key($platform, $channel);
            DB::table('admin_versions')->insertOrIgnore(['key' => $key, 'revision' => 0]);
            $lock = DB::table('admin_versions')->where('key', $key)->lockForUpdate()->first();
            if ($actor !== null) {
                $trusted = User::query()->whereKey($actor)->lockForUpdate()->first();
                abort_unless(app(AdminAccess::class)->allows($trusted), 403);
            }
            $revision = (int) $lock->revision;
            abort_if($expected !== $revision, 409, '发布列表已改变，请刷新后重试。');
            $query = $this->query($platform, $channel);
            $rows = (clone $query)->orderBy('id')->lockForUpdate()->get();
            $active = $this->active($rows);
            abort_if($activeCode !== null && ($active?->version_code ?? 0) !== $activeCode, 409, '活动版本已改变。');
            $before = $rows->map(fn ($row) => $this->snapshot($row))->all();

            if ($id !== null || $targetCode !== null) {
                $release = $id !== null ? $rows->firstWhere('id', $id) : $rows->firstWhere('version_code', $targetCode);
                abort_unless($release, 404, '找不到目标发布记录。');
            } else {
                $release = new AppReleaseVersion(['platform' => $platform, 'channel' => $channel, 'is_active' => false]);
            }

            if ($action === 'stage' || $action === 'upsert') {
                $this->assertUnique($rows, $attributes, $release->id, $action === 'stage');
                if ($action === 'stage') {
                    $this->assertNewer($active, $attributes);
                }
                $release->fill($attributes);
                abort_if($release->exists && ! $release->isDirty(), 409, '版本元数据未发生变化。');
            } elseif ($action === 'deactivate' || $action === 'suspend') {
                abort_unless($release->is_active, 409, '该发布已处于目标状态。');
                if ($action === 'suspend') {
                    abort_unless($release->published_at !== null
                        && hash_equals(strtoupper((string) $release->sha256), $expectedSha), 409, '暂停仅适用于摘要匹配的活动发布。');
                }
                $release->is_active = false;
            } else {
                abort_if($release->is_active, 409, '目标已经是活动版本。');
                $metadata = $this->validateMetadata($release->attributesToArray(), self::allowsLocalDownload($platform, $channel));
                if ($targetCode !== null) {
                    abort_unless(hash_equals($metadata['sha256'], $expectedSha), 409, '目标版本的摘要与已核验文件不一致。');
                    if ($action === 'rollback') {
                        abort_if($release->published_at === null || $active === null, 409, '回滚需要已发布的旧版本和当前活动版本。');
                    } else {
                        abort_if($release->published_at !== null, 409, '目标必须是未发布的暂存版本。');
                        $lastPublished = $rows->whereNotNull('published_at')->sortByDesc('version_code')->first();
                        if ($action === 'first-activate') {
                            abort_if($active !== null || $lastPublished !== null || $metadata['force_update']
                                || $this->firstActivationRecorded(), 409,
                                '首发需要空活动版本、无发布历史及关闭强制更新。');
                        } elseif ($action === 'recover') {
                            abort_unless($active === null && $lastPublished !== null && $this->suspendedRelease($rows) !== null,
                                409, '恢复发布需要已审计的暂停记录和空活动版本。');
                            $this->assertNewer($lastPublished, $metadata);
                        } else {
                            abort_if($platform === 'android' && $channel === 'stable' && $active === null, 409,
                                'Android stable 需使用首发或暂停后的恢复操作。');
                            $this->assertNewer($active, $metadata);
                            if ($platform === 'android' && $channel === 'stable') {
                                $this->assertNewer($lastPublished, $metadata);
                            }
                        }
                    }
                }
                if ($active !== null) {
                    $active->update(['is_active' => false]);
                }
                $release->is_active = true;
                $release->published_at ??= now();
            }
            $release->save();
            DB::table('admin_versions')->where('key', $key)->update(['revision' => $revision + 1]);
            $after = (clone $query)->orderBy('id')->get()->map(fn ($row) => $this->snapshot($row))->all();
            $source = $actor === null ? 'cli' : 'web';
            OperationAudit::record($actor, 'release.'.$source.'.'.$action, 'app_release', $release->id,
                $reason, $expected, ['revision' => $revision, 'releases' => $before],
                ['revision' => $revision + 1, 'releases' => $after] + $approval);

            return $release->refresh();
        }, 3);
    }

    private function snapshot(AppReleaseVersion $release): array
    {
        return ['changelog_sha256' => hash('sha256', (string) $release->changelog)]
            + $release->only(['id', 'platform', 'channel', 'version_name', 'version_code',
                'min_supported_version_name', 'download_url', 'sha256', 'force_update', 'is_active', 'published_at']);
    }
}
