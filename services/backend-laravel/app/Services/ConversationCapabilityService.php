<?php

namespace App\Services;

use App\Models\Conversation;
use App\Models\DatingMatch;
use App\Models\User;
use App\Models\UserBlock;

class ConversationCapabilityService
{
    /**
     * @return array<string, mixed>
     */
    public function authorizeSend(int $actorId, int $peerId, bool $lockMatch = false): array
    {
        $live = app(LiveConsentService::class);
        $scope = app(SyntheticConnectionScope::class);
        $inFixture = $scope->targetsFixtureRuntime();
        $blocked = UserBlock::query()->where(fn ($q) => $q->where('blocker_id', $actorId)->where('blocked_user_id', $peerId))
            ->orWhere(fn ($q) => $q->where('blocker_id', $peerId)->where('blocked_user_id', $actorId))->exists();
        $syntheticDenied = $inFixture
            ? ! $live->enabledForPair($actorId, $peerId)
            : (! app(MatchingDebugModeService::class)->includeSyntheticUsers()
                && (bool) User::query()->whereKey($peerId)->value('is_synthetic'));
        $roomKey = app(ConversationDomainService::class)->currentRoomKey($actorId, $peerId);
        $conversation = $roomKey === null ? null : Conversation::query()->where('room_key', $roomKey)->first();

        $matchQuery = DatingMatch::query()
            ->where('drop_released', true)
            ->where(fn ($q) => $q
                ->where(fn ($pair) => $pair->where('user_a', $actorId)->where('user_b', $peerId))
                ->orWhere(fn ($pair) => $pair->where('user_a', $peerId)->where('user_b', $actorId)))
            ->orderByRaw('CASE WHEN released_at IS NULL THEN 1 ELSE 0 END')
            ->orderByDesc('released_at')
            ->orderByDesc('id');
        if ($lockMatch) {
            $matchQuery->lockForUpdate();
        }
        $match = $inFixture ? $live->match($actorId, $peerId, $lockMatch) : $matchQuery->first();

        $departed = false;
        if ($conversation) {
            $departed = $conversation->members()
                ->whereIn('user_id', [$actorId, $peerId])
                ->whereNotNull('left_at')
                ->exists();
        }

        $allowed = $roomKey !== null && ! $blocked && ! $syntheticDenied && ($match !== null || $live->connection($actorId, $peerId) !== null) && ! $departed;
        if ($inFixture || $live->enabled() || $live->productionChatMode()) {
            $allowed = $allowed && ($live->gates($actorId, $peerId)['live_send_allowed'] ?? false);
        }

        return [
            'allowed' => $allowed,
            'room_key' => $allowed ? $roomKey : null,
            'reason_code' => $blocked
                ? 'moderation_blocked'
                : ($syntheticDenied || ! $match || $departed ? 'relationship_unavailable' : null),
            'actor_user_id' => $actorId,
            'peer_user_id' => $peerId,
            'dating_match_id' => $allowed && $match ? (int) $match->id : null,
            'conversation_id' => $conversation ? (int) $conversation->id : null,
        ];
    }

    public function evaluate(int $actorId, int $peerId, ?int $requiredMatchId = null): array
    {
        $live = app(LiveConsentService::class);
        $scope = app(SyntheticConnectionScope::class);
        $inFixture = $scope->targetsFixtureRuntime();
        $blocked = UserBlock::query()->where(fn ($q) => $q->where('blocker_id', $actorId)->where('blocked_user_id', $peerId))
            ->orWhere(fn ($q) => $q->where('blocker_id', $peerId)->where('blocked_user_id', $actorId))->exists();
        $roomKey = app(ConversationDomainService::class)->currentRoomKey($actorId, $peerId);
        $conversation = $roomKey === null ? null : Conversation::query()->where('room_key', $roomKey)
            ->withExists(['members as has_active_actor' => fn ($q) => $q->where('user_id', $actorId)->whereNull('left_at')])
            ->first();
        $releasedMatchQuery = DatingMatch::query()->where('drop_released', true)->where(fn ($q) => $q
            ->where(fn ($pair) => $pair->where('user_a', $actorId)->where('user_b', $peerId))
            ->orWhere(fn ($pair) => $pair->where('user_a', $peerId)->where('user_b', $actorId)));
        if ($requiredMatchId !== null) {
            $releasedMatchQuery->whereKey($requiredMatchId);
        }
        $fixtureMatch = $inFixture ? $live->match($actorId, $peerId) : null;
        $releasedMatch = ($inFixture
            ? ($fixtureMatch !== null && ($requiredMatchId === null || $fixtureMatch->id === $requiredMatchId))
            : $releasedMatchQuery->exists())
            || ($requiredMatchId === null && $live->connection($actorId, $peerId) !== null);
        $syntheticDenied = $inFixture
            ? ! $live->enabledForPair($actorId, $peerId)
            : (! app(MatchingDebugModeService::class)->includeSyntheticUsers()
                && (bool) User::query()->whereKey($peerId)->value('is_synthetic'));

        $canRead = $roomKey !== null && ! $blocked && app(SocialPolicy::class)->pairAllowed($actorId, $peerId)
            && ($conversation?->has_active_actor || $releasedMatch);
        $canMutate = $roomKey !== null && ! $blocked && ! $syntheticDenied && $releasedMatch;
        if ($inFixture || $live->enabled() || $live->productionChatMode()) {
            $gates = $live->gates($actorId, $peerId);
            $canRead = $canRead && ($gates['live_read_allowed'] ?? false);
            $canMutate = $canMutate && ($gates['live_send_allowed'] ?? false);
        }

        // The first authorized send creates the current generation's conversation and members.
        $canSubscribe = ! $inFixture && $canMutate && ($conversation === null
            ? $live->productionChatMode() && $canRead
            : $conversation->has_active_actor && $conversation->members()->where('user_id', $peerId)->whereNull('left_at')->exists());

        return [
            'can_list' => true,
            'can_read' => $canRead,
            'can_create' => $canMutate,
            'can_send' => $canMutate,
            'room_key' => $canRead ? $roomKey : null,
            'can_ws' => $canSubscribe,
            'reason_code' => $blocked ? 'moderation_blocked' : ($syntheticDenied ? 'relationship_unavailable' : (! $releasedMatch ? 'relationship_unavailable' : null)),
        ];
    }

    public function attachmentUploadsAvailable(): bool
    {
        return ! app(SyntheticConnectionScope::class)->targetsFixtureRuntime()
            || app(StagingSyntheticConnectionScope::class)->privateImagesEnabled();
    }

    public function canCreate(int $actorId, int $peerId): bool
    {
        return $this->evaluate($actorId, $peerId)['can_create'];
    }

    public function canRead(int $actorId, int $peerId): bool
    {
        return $this->evaluate($actorId, $peerId)['can_read'];
    }

    public function canSend(int $actorId, int $peerId): bool
    {
        return $this->evaluate($actorId, $peerId)['can_send'];
    }

    public function canWebSocket(int $actorId, int $peerId): bool
    {
        return $this->evaluate($actorId, $peerId)['can_ws'];
    }
}
