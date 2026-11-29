<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\AppReleaseVersion;
use App\Services\Admin\ReleaseManagement;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Throwable;

class AppVersionController extends Controller
{
    public function health(): JsonResponse
    {
        $checkedAt = now()->toIso8601String();
        $default = config('app_update.android', []);
        $checks = [
            'database' => [
                'ok' => true,
                'message' => 'ok',
            ],
            'config' => [
                'ok' => true,
                'message' => 'ok',
            ],
        ];
        $status = 'ok';

        try {
            DB::connection()->select('select 1 as health_check');
        } catch (Throwable) {
            $status = 'degraded';
            $checks['database'] = [
                'ok' => false,
                'message' => 'unavailable',
            ];
        }

        return response()->json([
            'status' => $status,
            'checked_at' => $checkedAt,
            'app_version' => (string) ($default['latest_version_name'] ?? 'unknown'),
            'app_version_code' => (int) ($default['latest_version_code'] ?? 0),
            'checks' => $checks,
        ]);
    }

    public function check(Request $request): JsonResponse
    {
        $data = $request->validate([
            'platform' => ['required', 'in:android,ios'],
            'channel' => ['nullable', 'string', 'max:32'],
            'version_name' => ['required', 'string', 'max:32'],
            'version_code' => ['nullable', 'integer', 'min:1'],
        ]);

        $platform = $data['platform'];
        $channel = (string) ($data['channel'] ?? 'stable');
        $clientVersion = (string) $data['version_name'];
        $clientCode = (int) ($data['version_code'] ?? 0);

        $allowLocal = ReleaseManagement::allowsLocalDownload($platform, $channel);
        $allowConfigFallback = $platform !== 'android' || $allowLocal;
        $release = null;
        try {
            $release = AppReleaseVersion::query()
                ->where('platform', $platform)
                ->where('channel', $channel)
                ->where('is_active', true)
                ->orderByDesc('version_code')
                ->orderByDesc('id')
                ->first();
        } catch (Throwable) {
            // Formal Android is unavailable without a confirmed active database record.
            $release = null;
        }
        if ($platform === 'android' && $channel === 'stable'
            && $clientCode < (int) config('app_update.android.first_release_signing_code', 0)) {
            // A legacy installation cannot upgrade in place across signing identities.
            $release = null;
        }

        $default = $allowConfigFallback ? config("app_update.$platform", []) : [];
        $latestVersionName = (string) ($release->version_name ?? ($default['latest_version_name'] ?? $clientVersion));
        $latestVersionCode = (int) ($release->version_code ?? ($default['latest_version_code'] ?? $clientCode));
        $downloadUrl = (string) ($release->download_url ?? ($default['download_url'] ?? ''));
        $changelog = (string) ($release->changelog ?? ($default['changelog'] ?? ''));
        $sha256 = (string) ($release->sha256 ?? ($default['sha256'] ?? ''));
        $minSupported = (string) ($release->min_supported_version_name ?? ($default['min_supported_version_name'] ?? $latestVersionName));
        $forceFlag = (bool) ($release->force_update ?? ($default['force_update'] ?? false));

        $verifiedMetadata = $allowLocal || (ReleaseManagement::validDownloadUrl($downloadUrl)
            && ReleaseManagement::validSha256($sha256)
            && $this->compareVersion($minSupported, $latestVersionName) <= 0);
        if (! $verifiedMetadata) {
            $downloadUrl = '';
            $sha256 = '';
        }
        $hasUpdate = $verifiedMetadata && $this->compareVersion($latestVersionName, $clientVersion) > 0;
        $belowMin = $this->compareVersion($minSupported, $clientVersion) > 0;
        $forceUpdate = $hasUpdate && ($forceFlag || $belowMin);

        return response()->json([
            'platform' => $platform,
            'channel' => $channel,
            'source' => $release !== null ? 'database' : ($allowConfigFallback ? 'config' : 'unavailable'),
            'client_version_name' => $clientVersion,
            'client_version_code' => $clientCode,
            'latest_version_name' => $latestVersionName,
            'latest_version_code' => $latestVersionCode,
            'min_supported_version_name' => $minSupported,
            'has_update' => $hasUpdate,
            'force_update' => $forceUpdate,
            'download_url' => $downloadUrl,
            'changelog' => $changelog,
            'sha256' => $sha256,
        ]);
    }

    private function compareVersion(string $left, string $right): int
    {
        $l = $this->parseVersion($left);
        $r = $this->parseVersion($right);
        for ($i = 0; $i < 4; $i++) {
            if ($l[$i] > $r[$i]) {
                return 1;
            }
            if ($l[$i] < $r[$i]) {
                return -1;
            }
        }

        return $this->comparePrerelease($l[4], $r[4]);
    }

    /**
     * Preserve legacy patch letters, with optional prerelease and build metadata.
     *
     * @return array{0:int,1:int,2:int,3:int,4:list<string>}
     */
    private function parseVersion(string $value): array
    {
        if (preg_match('/^\s*(\d+)\.(\d+)\.(\d+)([a-z]*)(?:-([0-9a-z-]+(?:\.[0-9a-z-]+)*))?(?:\+[0-9a-z-]+(?:\.[0-9a-z-]+)*)?\s*$/i', $value, $m) === 1) {
            $prerelease = (string) ($m[5] ?? '');

            return [
                (int) $m[1],
                (int) $m[2],
                (int) $m[3],
                $this->parseVersionSuffixRank(strtolower((string) $m[4])),
                $prerelease === '' ? [] : explode('.', $prerelease),
            ];
        }

        return [0, 0, 0, 0, []];
    }

    /**
     * @param list<string> $left
     * @param list<string> $right
     */
    private function comparePrerelease(array $left, array $right): int
    {
        if ($left === $right) {
            return 0;
        }
        if ($left === []) {
            return 1;
        }
        if ($right === []) {
            return -1;
        }

        $sharedLength = min(count($left), count($right));
        for ($i = 0; $i < $sharedLength; $i++) {
            $leftNumeric = ctype_digit($left[$i]);
            $rightNumeric = ctype_digit($right[$i]);
            if ($leftNumeric && $rightNumeric) {
                // Compare digit strings without integer overflow.
                $leftDigits = ltrim($left[$i], '0');
                $rightDigits = ltrim($right[$i], '0');
                $comparison = strlen($leftDigits) <=> strlen($rightDigits);
                if ($comparison === 0) {
                    $comparison = strcmp($leftDigits, $rightDigits);
                }
            } elseif ($leftNumeric !== $rightNumeric) {
                $comparison = $leftNumeric ? -1 : 1;
            } else {
                $comparison = strcmp($left[$i], $right[$i]);
            }

            if ($comparison !== 0) {
                return $comparison <=> 0;
            }
        }

        return count($left) <=> count($right);
    }

    private function parseVersionSuffixRank(string $suffix): int
    {
        $suffix = strtolower(trim($suffix));
        if ($suffix === '') {
            return 0;
        }

        $rank = 0;
        $chars = str_split($suffix);
        foreach ($chars as $char) {
            if ($char < 'a' || $char > 'z') {
                return 0;
            }
            $rank = ($rank * 26) + (ord($char) - 96);
        }

        return $rank;
    }
}

