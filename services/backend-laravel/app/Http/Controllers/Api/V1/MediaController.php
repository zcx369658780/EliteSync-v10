<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\ChatMessage;
use App\Models\MediaAsset;
use App\Models\StatusPost;
use App\Models\User;
use App\Services\LiveConsentService;
use App\Services\MediaAssetService;
use App\Services\PrivateVideoValidator;
use App\Services\SocialPolicy;
use App\Services\SyntheticConnectionScope;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Throwable;

class MediaController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $items = MediaAsset::query()
            ->where('owner_user_id', $request->user()->id)
            ->orderByDesc('id')
            ->limit(50)
            ->get();

        return response()->json([
            'ok' => true,
            'domain' => 'media',
            'items' => $items,
            'total' => $items->count(),
            'states' => ['pending', 'uploading', 'uploaded', 'processing', 'ready', 'failed', 'blocked', 'deleted'],
        ]);
    }

    public function store(Request $request, MediaAssetService $service): JsonResponse
    {
        $scope = app(SyntheticConnectionScope::class);
        $fixture = $scope->targetsFixtureRuntime();
        $live = app(LiveConsentService::class);
        $private = $live->enabled() || $fixture
            || ($live->productionChatMode() && $live->availableForActor((int) $request->user()->id));
        $disk = config('media.disk');
        if ($fixture) {
            abort_unless($scope->allowsActor((int) $request->user()->id) && $disk === 'v1011_relationship', 404);
            $request->validate(['media_type' => 'required|in:image', 'file' => 'required|mimetypes:image/png,image/jpeg']);
        } elseif (in_array($disk, ['v1009', 'v1011_relationship'], true)) {
            abort_unless($private, 404);
        }
        if ($private) {
            abort_unless(in_array($disk, ['v1007', 'v1009', 'v1011_relationship'], true), 422, 'private media configuration required');
            $request->validate(['media_type' => 'required|in:image,video,audio', 'file' => 'required|file', 'storage_key' => 'prohibited', 'public_url' => 'prohibited']);
            if ($request->input('media_type') === 'video') {
                abort_unless(in_array($disk, ['v1009', 'v1011_relationship'], true), 422, 'private video configuration required');
            } elseif ($request->input('media_type') === 'image') {
                $request->validate(['file' => 'required|image|max:5120']);
            } else {
                $request->validate(['file' => 'required|file|max:5120']);
            }
        }
        $data = $request->validate([
            'media_type' => ['required', 'string', 'max:24'],
            'file' => ['nullable', 'file'],
            'original_name' => ['nullable', 'string', 'max:255'],
            'mime_type' => ['nullable', 'string', 'max:128'],
            'size_bytes' => ['nullable', 'integer', 'min:0'],
            'width' => ['nullable', 'integer', 'min:0'],
            'height' => ['nullable', 'integer', 'min:0'],
            'duration_ms' => ['nullable', 'integer', 'min:0'],
            'sha256' => ['nullable', 'string', 'size:64'],
            'storage_key' => ['nullable', 'string', 'max:255'],
            'public_url' => ['nullable', 'string', 'max:512'],
            'metadata' => ['nullable', 'array'],
        ]);
        if ($private && $data['media_type'] === 'image') {
            $data += $request->validate(['client_upload_id' => 'sometimes|required|uuid']);
        }

        if ($private && $request->input('media_type') === 'video') {
            $data = array_merge($data, app(PrivateVideoValidator::class)->validate($request->file('file')));
        }

        if ($request->input('media_type') === 'audio') {
            abort_unless($private, 404);
            $data = array_merge($data, app(\App\Services\PrivateAudioValidator::class)->validate($request->file('file')));
        }

        try {
            if ($request->hasFile('file')) {
                $file = $request->file('file');
                $data['mime_type'] = $request->input('media_type') === 'audio' ? 'audio/mp4'
                    : (string) ($private ? $file?->getMimeType() : ($data['mime_type'] ?? $file?->getMimeType() ?? ''));
                $data['size_bytes'] = (int) ($private ? $file?->getSize() : ($data['size_bytes'] ?? $file?->getSize() ?? 0));

                if (isset($data['client_upload_id'])) {
                    $asset = $service->registerPrivateImageRetry($request->user(), $file, $data, $disk);
                } else {
                    $asset = $service->registerUploaded($request->user(), $file, $data);
                }
            } else {
                $asset = $service->registerDraft($request->user(), $data);
            }
        } catch (HttpExceptionInterface $e) {
            throw $e;
        } catch (Throwable $e) {
            Log::error('media_upload_failed', [
                'owner_user_id' => (int) $request->user()->id,
                'media_type' => (string) ($data['media_type'] ?? 'file'),
                'message' => $e->getMessage(),
            ]);

            return response()->json([
                'ok' => false,
                'domain' => 'media',
                'message' => 'media upload failed',
            ], 500);
        }

        Log::info('media_asset_saved', [
            'asset_id' => (int) $asset->id,
            'owner_user_id' => (int) $request->user()->id,
            'media_type' => (string) $asset->media_type,
            'storage_disk' => (string) $asset->storage_disk,
        ]);

        if (in_array((string) $asset->error_code, ['mime_not_allowed', 'upload_too_large'], true)) {
            return response()->json([
                'ok' => false,
                'domain' => 'media',
                'message' => (string) ($asset->error_message ?? 'media upload rejected'),
                'asset' => $asset,
                'states' => ['pending', 'uploading', 'uploaded', 'processing', 'ready', 'failed', 'blocked', 'deleted'],
            ], 422);
        }

        return response()->json([
            'ok' => true,
            'domain' => 'media',
            'asset' => $asset,
            'states' => ['pending', 'uploading', 'uploaded', 'processing', 'ready', 'failed', 'blocked', 'deleted'],
        ]);
    }

    public function show(Request $request, int $assetId): JsonResponse
    {
        $asset = MediaAsset::query()
            ->where('owner_user_id', $request->user()->id)
            ->find($assetId);

        if (! $asset) {
            return response()->json(['message' => 'media asset not found'], 404);
        }

        return response()->json([
            'ok' => true,
            'domain' => 'media',
            'asset' => $asset,
        ]);
    }

    public function content(Request $request, int $assetId)
    {
        $asset = MediaAsset::query()->find($assetId);
        // Showcase reads require current draft/publication membership and audience.
        abort_if($asset?->storage_disk === 'v1016_showcase', 404, 'unavailable');
        if ($asset && in_array($asset->storage_disk, ['v1007', 'v1009', 'v1011_relationship'], true)) {
            return $this->privateContent($request, $assetId, (int) $asset->owner_user_id);
        }

        if (! $asset) {
            return response()->json(['message' => 'media asset not found'], 404);
        }

        if ((int) $asset->owner_user_id !== (int) $request->user()?->id) {
            return response()->json(['message' => 'media asset unavailable'], 404);
        }
        if (! $asset->isBackingObjectAvailable()) {
            return response()->json([
                'message' => 'media asset unavailable',
            ], 404);
        }

        try {
            $disk = Storage::disk((string) $asset->storage_disk);
            $storageKey = (string) $asset->storage_key;

            if ($storageKey !== '') {
                $path = method_exists($disk, 'path') ? $disk->path($storageKey) : null;
                if (is_string($path) && $path !== '' && is_file($path)) {
                    return response()->file($path, [
                        'Content-Type' => (string) ($asset->mime_type ?? 'application/octet-stream'),
                        'Cache-Control' => $asset->storage_disk === 'v1007' ? 'private, no-store' : 'private, no-store',
                    ]);
                }

                if (method_exists($disk, 'response')) {
                    return $disk->response($storageKey, null, [
                        'Content-Type' => (string) ($asset->mime_type ?? 'application/octet-stream'),
                        'Cache-Control' => 'private, no-store',
                    ]);
                }
            }
        } catch (Throwable $e) {
            Log::warning('media_content_stream_failed', [
                'asset_id' => (int) $asset->id,
                'message' => $e->getMessage(),
            ]);
        }

        return response()->json([
            'message' => 'media asset unavailable',
        ], 404);
    }

    private function privateContent(Request $request, int $id, int $owner)
    {
        $viewer = auth('sanctum')->user();
        $service = app(LiveConsentService::class);
        $scope = app(SyntheticConnectionScope::class);
        if (! $viewer || (! $service->enabled() && ! $service->productionChatMode() &&
            (! $scope->allowsActor((int) $viewer->id) || ! $scope->allowsActor($owner)))) {
            return response()->json(['message' => 'media asset unavailable'], 404);
        }

        // Candidate discovery must not establish this transaction's RR snapshot
        // before a pending revocation releases its coordinated user locks.
        $candidates = ChatMessage::whereHas('attachments', fn ($q) => $q->where('media_asset_id', $id))->get(['sender_id', 'receiver_id']);
        $participants = $candidates->flatMap(fn ($m) => [(int) $m->sender_id, (int) $m->receiver_id])
            ->push((int) $viewer->id, $owner)->unique()->sort()->values()->all();

        return DB::transaction(function () use ($viewer, $service, $scope, $id, $owner, $participants) {
            app(\App\Services\JourneyStore::class)->users($participants,true);
            abort_if($service->productionChatMode() &&
                (! $service->availableForActor((int) $viewer->id) || ! $service->availableForActor($owner)), 404, 'unavailable');
            abort_if($scope->targetsFixtureRuntime() &&
                (! $scope->allowsActor((int) $viewer->id) || ! $scope->allowsActor($owner)), 404, 'unavailable');
            $users = User::whereIn('id', $participants)->orderBy('id')->lockForUpdate()->get()->keyBy('id');
            if (! $users->get($viewer->id) || $users->get($viewer->id)->disabled || ! $users->get($owner) || $users->get($owner)->disabled) {
                return response()->json(['message' => 'media asset unavailable'], 404);
            }
            // Re-read attachment identities only after all candidate users are
            // locked. New participants require a new request, never late locks.
            $linked = ChatMessage::whereHas('attachments', fn ($q) => $q->where('media_asset_id', $id))->get(['sender_id', 'receiver_id', 'room_id']);
            $currentParticipants = $linked->flatMap(fn ($m) => [(int) $m->sender_id, (int) $m->receiver_id]);
            if ($currentParticipants->diff($participants)->isNotEmpty()) {
                return response()->json(['message' => 'media asset unavailable'], 404);
            }
            $asset = MediaAsset::whereKey($id)->lockForUpdate()->first();
            if (! $asset || (int) $asset->owner_user_id !== $owner) {
                return response()->json(['message' => 'media asset unavailable'], 404);
            }
            $allowed = $linked->isEmpty() && (int) $viewer->id === $owner;
            if (app(SocialPolicy::class)->pairAllowed((int) $viewer->id, $owner)) {
                $posts = StatusPost::where('cover_media_asset_id', $id)->where('author_user_id', $owner)
                    ->where('is_deleted', false)->orderBy('id')->lockForUpdate()->get();
                foreach ($posts as $post) {
                    if (app(\App\Services\PostAudience::class)->coverAllowedLocked($post, (int) $viewer->id)) {
                        $allowed = true;
                        break;
                    }
                }
            }

            foreach ($linked as $m) {
                if ((int) $m->sender_id === (int) $viewer->id || (int) $m->receiver_id === (int) $viewer->id) {
                    $peer = (int) ($m->sender_id == $viewer->id ? $m->receiver_id : $m->sender_id);
                    $allowed = $allowed || $m->room_id === $service->liveRoomKey((int) $viewer->id, $peer);
                }
            }
            if (! $allowed || ! $asset || ! in_array($asset->storage_disk, ['v1007', 'v1009', 'v1011_relationship'], true)
                || (in_array($asset->storage_disk, ['v1009', 'v1011_relationship'], true) && $asset->status !== 'ready') || ! $asset->isBackingObjectAvailable()) {
                return response()->json(['message' => 'media asset unavailable'], 404);
            }
            $response = response()->file(Storage::disk($asset->storage_disk)->path($asset->storage_key), ['Content-Type' => $asset->mime_type, 'X-Content-Type-Options' => 'nosniff']);
            $response->setPrivate();
            $response->headers->set('Cache-Control', 'private, no-store, max-age=0');
            $response->headers->set('Accept-Ranges', 'bytes');
            $response->headers->set('Vary', 'Authorization, Cookie');

            return $response;
        });
    }
}
