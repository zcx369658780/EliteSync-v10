<?php

namespace App\Services;

use App\Models\ChatMessage;
use App\Models\Conversation;
use App\Models\ConversationMatchLink;
use App\Models\ConversationMember;
use App\Models\MediaAsset;
use App\Models\MessageAttachment;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class ConversationAtomicSendService
{
    public function __construct(
        private readonly ConversationCapabilityService $capabilities,
        private readonly EventLogger $events,
        private readonly NotificationService $notifications,
    ) {}

    public function fingerprint(int $receiverId, string $content, array $attachmentIds, ?int $replyToMessageId = null): string
    {
        return \App\Domain\MessagingReplayContract::fingerprint($receiverId, $content, $attachmentIds, $replyToMessageId);
    }

    /** @return array<string, mixed>|null */
    public function replay(int $senderId, string $clientMessageId, string $fingerprint, ?int $receiverId = null): ?array
    {
        $message = ChatMessage::query()
            ->where('sender_id', $senderId)
            ->where('client_message_id', $clientMessageId)
            ->first();

        return $message ? $this->replayResult($message, $fingerprint, $receiverId) : null;
    }

    /** @return array<string, mixed> */
    public function preflightAttachments(int $senderId, array $attachmentIds): array
    {
        if ($attachmentIds === []) {
            return ['ok' => true];
        }

        $assets = MediaAsset::query()->whereIn('id', $attachmentIds)->get()->keyBy('id');
        $consent = app(LiveConsentService::class);
        foreach ($attachmentIds as $id) {
            $asset = $assets->get($id);
            if (! $asset || (int) $asset->owner_user_id !== $senderId) {
                return ['ok' => false, 'status' => 422, 'code' => 'attachment_unavailable'];
            }
            if (($consent->enabled() || $consent->productionChatMode()) && ! in_array($asset->storage_disk, ['v1007', 'v1009', 'v1011_relationship'], true)) {
                return ['ok' => false, 'status' => 422, 'code' => 'private_attachment_required'];
            }
        }
        foreach ($attachmentIds as $id) {
            if ((string) $assets->get($id)->status !== 'ready') {
                return ['ok' => false, 'status' => 409, 'code' => 'attachment_not_ready', 'retry_safe' => true];
            }
        }

        return ['ok' => true];
    }

    /** @return array<string, mixed> */
    public function send(
        User $sender,
        int $receiverId,
        string $content,
        array $attachmentIds,
        ?string $clientMessageId,
        ?string $fingerprint,
        string $appVersion,
        string $sourcePage,
        ?int $replyToMessageId = null,
        ?string $expectedRoomKey = null,
    ): array {
        return DB::transaction(function () use ($sender, $receiverId, $content, $attachmentIds, $clientMessageId, $fingerprint, $appVersion, $sourcePage, $replyToMessageId, $expectedRoomKey) {
            // No consistent read may precede the pair lock under MariaDB RR.
            $pair = User::lockCurrentRows([(int) $sender->id, $receiverId]);
            foreach ([(int) $sender->id, $receiverId] as $id) {
                $current = $pair->get($id);
                if (!$current || $current->disabled || ($current->account_status ?? 'active') !== 'active') {
                    return ['ok'=>false,'status'=>404,'message'=>'chat unavailable'];
                }
            }
            $token = $sender->currentAccessToken();
            if ($token instanceof \Laravel\Sanctum\PersonalAccessToken && $token->getKey()) {
                $freshToken = \Laravel\Sanctum\PersonalAccessToken::whereKey($token->getKey())->lockForUpdate()->first();
                abort_unless($freshToken && (int)$freshToken->tokenable_id === (int)$sender->id
                    && $freshToken->tokenable_type === $sender->getMorphClass(), 401, 'SESSION_REVOKED');
                abort_if($freshToken->expires_at && $freshToken->expires_at->lte(now('UTC')), 401, 'ONLINE_LOGIN_EXPIRED');
            }
            $authorization = null;
            if ($expectedRoomKey !== null) {
                $authorization = $this->capabilities->authorizeSend((int) $sender->id, $receiverId, true);
                if (! $authorization['allowed'] || $authorization['room_key'] !== $expectedRoomKey) {
                    return ['ok' => false, 'status' => 404, 'message' => 'chat unavailable'];
                }
            }
            if ($clientMessageId !== null) {
                $replay = $this->replay((int) $sender->id, $clientMessageId, (string) $fingerprint, $receiverId);
                if ($replay) {
                    return $replay;
                }
            }
            $authorization ??= $this->capabilities->authorizeSend((int) $sender->id, $receiverId, true);
            if (! $authorization['allowed']) {
                return ['ok' => false, 'status' => 404, 'message' => 'chat unavailable'];
            }

            $assetsResult = $this->lockedReadyAssets((int) $sender->id, $attachmentIds);
            if (! $assetsResult['ok']) {
                return $assetsResult;
            }

            $roomKey = $authorization['room_key'];
            if (str_starts_with($roomKey, 'cn:') && MessageAttachment::query()
                ->whereIn('media_asset_id', $attachmentIds)
                ->whereHas('message', fn ($query) => $query->where('room_id', '<>', $roomKey))
                ->exists()) {
                return ['ok' => false, 'status' => 422, 'code' => 'attachment_unavailable'];
            }
            if ($replyToMessageId !== null) {
                $original = ChatMessage::whereKey($replyToMessageId)->where('room_id', $roomKey)->lockForUpdate()->first();
                if (! $original || ! $this->capabilities->canRead((int) $sender->id, $receiverId)) {
                    return ['ok' => false, 'status' => 422, 'code' => 'reply_unavailable'];
                }
            }
            Conversation::query()->firstOrCreate(
                ['room_key' => $roomKey],
                [
                    'room_type' => 'direct',
                    'title' => null,
                    'status' => 'active',
                    'created_by' => (int) $sender->id,
                ],
            );
            $conversation = Conversation::query()
                ->where('room_key', $roomKey)
                ->lockForUpdate()
                ->firstOrFail();

            foreach ([(int) $sender->id, $receiverId] as $memberId) {
                ConversationMember::query()->firstOrCreate(
                    ['conversation_id' => $conversation->id, 'user_id' => $memberId],
                    ['role' => 'member', 'joined_at' => now(), 'left_at' => null],
                );
                $member = ConversationMember::query()
                    ->where('conversation_id', $conversation->id)
                    ->where('user_id', $memberId)
                    ->lockForUpdate()
                    ->firstOrFail();
                if ($member->left_at !== null) {
                    throw new RuntimeException('departed conversation member');
                }
            }

            $matchId = $authorization['dating_match_id'];
            if ($matchId !== null) {
                ConversationMatchLink::query()->firstOrCreate(
                    ['dating_match_id' => $matchId],
                    ['conversation_id' => $conversation->id, 'linked_at' => now()],
                );
                $link = ConversationMatchLink::query()
                    ->where('dating_match_id', $matchId)
                    ->lockForUpdate()
                    ->firstOrFail();
                if ((int) $link->conversation_id !== (int) $conversation->id && ! str_starts_with($roomKey, 'cn:')) {
                    throw new RuntimeException('match link conversation invariant violation');
                }
            }

            if ($clientMessageId === null) {
                $message = ChatMessage::query()->create([
                    'room_id' => $roomKey,
                    'sender_id' => (int) $sender->id,
                    'receiver_id' => $receiverId,
                    'content' => $content,
                    'client_message_id' => $clientMessageId,
                    'request_fingerprint' => $fingerprint,
                    'reply_to_message_id' => $replyToMessageId,
                ]);
            } else {
                $message = ChatMessage::query()->firstOrCreate(
                    ['sender_id' => (int) $sender->id, 'client_message_id' => $clientMessageId],
                    [
                        'room_id' => $roomKey,
                        'receiver_id' => $receiverId,
                        'content' => $content,
                        'request_fingerprint' => $fingerprint,
                    'reply_to_message_id' => $replyToMessageId,
                    ],
                );
                if (! $message->wasRecentlyCreated) {
                    return $this->replayResult($message, (string) $fingerprint, $receiverId);
                }
            }

            foreach ($attachmentIds as $index => $assetId) {
                $asset = $assetsResult['assets']->get($assetId);
                MessageAttachment::query()->create([
                    'message_id' => $message->id,
                    'media_asset_id' => $asset->id,
                    'attachment_type' => $this->attachmentType((string) $asset->media_type),
                    'sort_order' => $index,
                    'metadata' => ['media_type' => (string) $asset->media_type, 'status' => (string) $asset->status],
                ]);
            }

            $conversation->forceFill([
                'last_message_id' => $message->id,
                'last_sender_id' => (int) $sender->id,
                'last_message_at' => $message->created_at ?? now(),
            ])->save();

            $this->events->log(
                eventName: 'message_sent',
                actorUserId: (int) $sender->id,
                targetUserId: $receiverId,
                matchId: $matchId,
                payload: [
                    'message_id' => (int) $message->id,
                    'conversation_id' => (int) $conversation->id,
                    'dating_match_id' => $matchId,
                    'attachment_count' => count($attachmentIds),
                    'app_version' => $appVersion,
                    'source_page' => $sourcePage,
                ],
            );

            $message->load('attachments.mediaAsset');
            $this->notifications->createForUser(
                userId: $receiverId,
                kind: 'message',
                title: NotificationService::MESSAGE_TITLE,
                body: NotificationService::MESSAGE_BODY,
                payload: [
                    'message_id' => (int) $message->id,
                    'source' => 'message',
                ],
                sourceEventKey: 'message:'.$message->id,
            );

            return [
                'ok' => true,
                'message' => $message,
                'conversation_id' => (int) $conversation->id,
                'client_message_id' => $clientMessageId,
                'idempotent_replay' => false,
            ];
        });
    }

    /** @return array<string, mixed> */
    private function lockedReadyAssets(int $senderId, array $attachmentIds): array
    {
        if ($attachmentIds === []) {
            return ['ok' => true, 'assets' => collect()];
        }
        if (! $this->capabilities->attachmentUploadsAvailable()) {
            return ['ok' => false, 'status' => 422, 'code' => 'fixture_text_only'];
        }
        $assets = MediaAsset::query()->whereIn('id', $attachmentIds)->lockForUpdate()->get()->keyBy('id');
        $consent = app(LiveConsentService::class);
        if (($consent->enabled() || $consent->productionChatMode()) && $assets->contains(fn ($asset) => ! in_array($asset->storage_disk, ['v1007', 'v1009', 'v1011_relationship'], true))) {
            return ['ok' => false, 'status' => 422, 'code' => 'private_attachment_required'];
        }
        foreach ($attachmentIds as $id) {
            $asset = $assets->get($id);
            if (! $asset || (int) $asset->owner_user_id !== $senderId) {
                return ['ok' => false, 'status' => 422, 'code' => 'attachment_unavailable'];
            }
            if (app(SyntheticConnectionScope::class)->targetsFixtureRuntime()
                && ($asset->media_type !== 'image' || $asset->storage_disk !== 'v1011_relationship')) {
                return ['ok' => false, 'status' => 422, 'code' => 'private_attachment_required'];
            }
        }
        foreach ($attachmentIds as $id) {
            if ((string) $assets->get($id)->status !== 'ready') {
                return ['ok' => false, 'status' => 409, 'code' => 'attachment_not_ready', 'retry_safe' => true];
            }
        }

        return ['ok' => true, 'assets' => $assets];
    }

    /** @return array<string, mixed> */
    private function replayResult(ChatMessage $message, string $fingerprint, ?int $receiverId = null): array
    {
        $authorization = $this->capabilities->authorizeSend((int) $message->sender_id, (int) $message->receiver_id, true);
        $decision = \App\Domain\MessagingReplayContract::replayDecision(
            (int)$message->sender_id, (int)$message->receiver_id, (int)$message->sender_id,
            $receiverId ?? (int)$message->receiver_id, (string)$message->request_fingerprint, $fingerprint,
            $authorization['allowed'] && $message->room_id === $authorization['room_key'],
        );
        if ($decision === 'UNAVAILABLE') {
            return ['ok' => false, 'status' => 404, 'code' => 'conversation_unavailable'];
        }
        if ($decision === 'CONFLICT') {
            return [
                'ok' => false,
                'status' => 409,
                'message' => 'client message id payload mismatch',
                'code' => 'client_message_id_payload_mismatch',
            ];
        }
        $conversation = Conversation::query()->where('room_key', $message->room_id)->first();
        if (! $conversation) {
            throw new RuntimeException('idempotent message conversation missing');
        }

        return [
            'ok' => true,
            'message' => $message->load('attachments.mediaAsset'),
            'conversation_id' => (int) $conversation->id,
            'client_message_id' => (string) $message->client_message_id,
            'idempotent_replay' => true,
        ];
    }

    private function attachmentType(string $mediaType): string
    {
        if ($mediaType === 'audio') return 'audio';
        return str_starts_with($mediaType, 'video') || $mediaType === 'video'
            ? 'video'
            : (str_starts_with($mediaType, 'image') || $mediaType === 'image' ? 'image' : 'media');
    }
}
