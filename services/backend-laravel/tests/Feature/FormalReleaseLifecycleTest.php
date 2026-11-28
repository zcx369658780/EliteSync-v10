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
        $service->transition('android', 'stable', 'activate', 1020000, $sha, 1, 0, 'fixture');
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
