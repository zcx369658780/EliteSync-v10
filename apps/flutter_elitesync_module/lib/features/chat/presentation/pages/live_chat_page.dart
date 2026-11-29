import 'package:flutter_elitesync_module/app/config/v2_product_build.dart';
import 'package:flutter_elitesync_module/design_system/components/layout/app_scaffold.dart';
import 'package:flutter_elitesync_module/design_system/components/layout/ui_s3_canvas.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/voice_memo_panel.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/private_audio_player.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/pages/conversation_search_page.dart';
import 'package:flutter_elitesync_module/features/profile/avatar/authenticated_avatar.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:go_router/go_router.dart';
import 'package:flutter_elitesync_module/app/router/app_route_names.dart';
import 'package:flutter_elitesync_module/features/rtc/presentation/providers/rtc_providers.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/private_video_player.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import '../../domain/entities/chat_send_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/chat_send_attempt.dart';
import 'package:flutter_elitesync_module/features/chat/domain/offline_chat_text.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/providers/chat_providers.dart';
import 'package:flutter_elitesync_module/features/relationships_v1011/relationship_api.dart';
import 'package:flutter_elitesync_module/core/storage/private_cache_service.dart';
import 'package:flutter_elitesync_module/core/network/network_result.dart';
import 'package:flutter_elitesync_module/core/network/transport_error.dart';
import 'package:flutter_elitesync_module/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';
import 'package:flutter_elitesync_module/shared/providers/session_provider.dart';
import 'package:flutter_elitesync_module/features/chat/data/gateway/chat_media_gateway.dart';

final liveChatMediaGatewayProvider = Provider<ChatMediaGateway>(
  (ref) => PlatformChatMediaGateway(apiClient: ref.watch(apiClientProvider)),
);

class LiveChatPage extends ConsumerStatefulWidget {
  const LiveChatPage({super.key, required this.peerId});
  final int peerId;
  @override
  ConsumerState<LiveChatPage> createState() => _LiveChatPageState();
}

class _LiveChatPageState extends ConsumerState<LiveChatPage>
    with WidgetsBindingObserver {
  ChatSendAttempt? _attempt;
  int? _replyId;
  String? _replyLabel;
  final _acknowledged = <int>{};
  final _ackPending = <int>{};
  int? _retryAsset;
  String? _attachmentRejection;
  bool? _canSendAttachments;
  String? _sendStatus;
  bool _foreground = true;
  bool _offline = false;
  bool _sessionChanged = false;
  bool _timeLocked = false;
  bool _hadTrustedCache = false;
  bool _draftLoaded = false;
  bool _draftBusy = false;
  String? _draftStatus;
  bool _picking = false;
  int _peerEpoch = 0;
  ChatPickedMedia? _pendingMedia;
  String? _pendingMediaRoom;
  ChatAttachmentKind? _pendingMediaKind;
  int? _readyMediaAsset;
  String? _uploadStatus;
  StreamSubscription? _socket;
  String get _cacheKey => 'live-chat:${widget.peerId}';
  String get _draftKey => 'live-chat-draft:${widget.peerId}';
  PrivateCacheService get _cache =>
      PrivateCacheService.forStorage(ref.read(secureStorageProvider));

  final _text = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  Map<int, Uint8List> _images = {};
  int? _previewImageId;
  String? _error;
  bool _busy = false;
  bool _loading = false;
  bool _loadingOlder = false;
  bool _blockBusy = false;
  bool _blockNeedsReadback = false;
  Object? _retryRead;
  bool _retryReadFailed = false;
  bool get _writeControlsAvailable =>
      _error == null && !_offline && !_blockNeedsReadback;
  bool get _attachmentControlsAvailable =>
      _writeControlsAvailable && _canSendAttachments == true;
  int? _queuedHistoryEpoch;
  bool _hasOlder = false;
  bool _historyExpanded = false;
  String? _historyError;
  Timer? _timer;
  Timer? _offlineExpiry;
  late final ValueListenable<RetainedListAuthority?> _retainedListAuthority;
  String? _lastObservedListRoom;
  @override
  void initState() {
    super.initState();
    _retainedListAuthority = _cache.retainedListAuthority
      ..addListener(_handleRetainedListAuthority);
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_load);
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await _retentionTick();
      if (mounted && _foreground && !_sessionChanged && !_timeLocked) {
        await _load();
      }
    });
  }

  void _handleRetainedListAuthority() {
    final authority = _retainedListAuthority.value;
    if (!mounted ||
        !_foreground ||
        _sessionChanged ||
        _timeLocked ||
        authority == null) {
      return;
    }
    final room = authority.rooms[widget.peerId];
    final changedRoom =
        room != null &&
        (_roomKey != null
            ? room != _roomKey
            : _loading && room != _lastObservedListRoom);
    if (room != null) _lastObservedListRoom = room;
    if (!changedRoom && (!authority.recovered || !_offline)) return;
    _reject(
      changedRoom ? '会话已更新，正在重新读取。' : '网络已恢复，正在重新验证对话。',
      preserveAttempt: !changedRoom,
    );
    _offline = false;
    scheduleMicrotask(_load);
  }

  Future<void> _retentionTick() async {
    if (!_foreground ||
        _timeLocked ||
        (!_hadTrustedCache && _messages.isEmpty)) {
      return;
    }
    final epoch = _epoch;
    final session = _session;
    final cache = _cache;
    final revalidation = cache.onlineRevalidationEpoch;
    final receipt = await cache.purgeExpired();
    if (!mounted || epoch != _epoch || !identical(_session, session)) return;
    final saved = _offline
        ? await cache.readOfflineChatText(widget.peerId)
        : await cache.readOnlineAuthorized(_cacheKey);
    if (!mounted || epoch != _epoch || !identical(_session, session)) return;
    if (_offline &&
        !cache.isOffline &&
        cache.isUnlocked &&
        receipt.status == PrivateCachePurgeStatus.notDue) {
      // Another retained page recovered first. Hide this page's old offline
      // copy until its own current read, instead of treating a mode change as
      // a broken login or expired clock.
      _reject('网络已恢复，正在重新验证对话。', preserveAttempt: true);
      _offline = false;
      return;
    }
    if (receipt.status == PrivateCachePurgeStatus.notDue &&
        (_loading ||
            _loadingOlder ||
            revalidation != cache.onlineRevalidationEpoch)) {
      return;
    }
    if (_offline &&
        saved == null &&
        cache.isUnlocked &&
        receipt.status == PrivateCachePurgeStatus.notDue) {
      _expireOfflineReading();
      return;
    }
    if ((saved == null && (_messages.isNotEmpty || _images.isNotEmpty)) ||
        receipt.status != PrivateCachePurgeStatus.notDue ||
        !cache.isUnlocked) {
      _reject(
        receipt.status == PrivateCachePurgeStatus.completed
            ? '30天期限已到，本账户离线缓存已清理。'
            : '可信时间或缓存校验失效，私密内容已锁定。',
      );
      setState(() => _timeLocked = true);
    }
  }

  @override
  void didUpdateWidget(covariant LiveChatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.peerId == widget.peerId) return;
    _lastObservedListRoom = null;
    _peerEpoch++;
    _picking = false;
    _blockBusy = false;
    _blockNeedsReadback = false;
    _retryRead = null;
    _retryReadFailed = false;
    _reject('正在加载对话。');
    _session = null;
    _offline = false;
    _sessionChanged = false;
    _timeLocked = false;
    _hadTrustedCache = false;
    Future.microtask(_load);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _retainedListAuthority.removeListener(_handleRetainedListAuthority);
    _cancelSocket();
    _timer?.cancel();
    _offlineExpiry?.cancel();
    _uploadCancellation.cancel('Page disposed');
    _evictImages();
    _text.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Duplicate resumed notifications do not start another trust epoch while
      // the current read may still be serializing its authorized cache copy.
      if (_foreground) return;
      _foreground = true;
      _offline = false;
      _cache.beginForegroundRevalidation();
      // Retained routes also invalidate shared grants during this notification.
      // Start the read after all lifecycle observers have handled the resume.
      scheduleMicrotask(_load);
    } else {
      _cancelSocket();
      _foreground = false;
      // Cancellation does not prove that the server did not commit this POST.
      _reject(
        '返回应用后需联网重新验证会话。',
        preserveAttempt: _picking || _attempt != null,
        preserveRoom: true,
      );
    }
  }

  SessionState? _session;
  String? _roomKey;
  int _epoch = 0;
  int _avatarRefresh = 0;
  CancelToken _uploadCancellation = CancelToken();

  bool _current(SessionState session, int epoch) =>
      mounted &&
      epoch == _epoch &&
      _foreground &&
      !_sessionChanged &&
      !_timeLocked &&
      identical(ref.read(sessionProvider).asData?.value, session);

  bool _changedRoom(Map<String, dynamic> data) =>
      data['room_key'] != _roomKey &&
      (_roomKey != null || _messages.isNotEmpty);

  void _invalidateRoomAuthority() {
    _cache.beginOnlineRevalidation();
    ref.read(relationshipAuthorityEpochProvider.notifier).invalidate();
  }

  void _reloadForNewRoom() {
    _invalidateRoomAuthority();
    _reject('会话已更新，正在重新读取。');
    unawaited(_load());
  }

  void _cancelSocket() {
    final socket = _socket;
    _socket = null;
    if (socket != null) unawaited(socket.cancel());
  }

  void _expireOfflineReading() {
    _hadTrustedCache = false;
    _cache.revokeObject(_cacheKey);
    _reject('离线阅读授权已到期，请联网重新核验。', preserveAttempt: true);
  }

  void _evictImages({Map<int, Uint8List> retaining = const {}}) {
    for (final entry in _images.entries) {
      if (!identical(entry.value, retaining[entry.key])) {
        unawaited(MemoryImage(entry.value).evict());
      }
    }
  }

  void _reject(
    String message, {
    bool preserveAttempt = false,
    bool preserveRoom = false,
  }) {
    _cancelSocket();
    _offlineExpiry?.cancel();
    _evictImages();
    if (!mounted) return;
    setState(() {
      _epoch++;
      _uploadCancellation.cancel('Request session invalidated');
      _uploadCancellation = CancelToken();
      _messages = [];
      _replyId = null;
      _replyLabel = null;
      // Retain the generation for revalidation of a suspended page or send.
      if (!preserveRoom && (!preserveAttempt || _attempt == null)) {
        _roomKey = null;
      }
      _acknowledged.clear();
      _ackPending.clear();
      _images = {};
      _previewImageId = null;
      _loadingOlder = false;
      _queuedHistoryEpoch = null;
      _hasOlder = false;
      _historyExpanded = false;
      _historyError = null;
      _canSendAttachments = null;
      _pendingMedia = null;
      _pendingMediaRoom = null;
      _pendingMediaKind = null;
      _readyMediaAsset = null;
      _uploadStatus = null;
      _draftLoaded = false;
      _draftStatus = null;
      _draftBusy = false;
      if (!preserveAttempt) {
        _text.clear();
        _attempt = null;
        _retryAsset = null;
        _attachmentRejection = null;
        _sendStatus = null;
      }
      _error = message;
      _loading = false;
      _busy = false;
    });
  }

  Map<String, dynamic> _offlineSnapshot(
    List<Map<String, dynamic>> messages,
    Object? receipt,
  ) {
    const budget = 256 * 1024;
    final roomKey = _roomKey;
    final selected = <Map<String, dynamic>>[];
    if (roomKey != null && receipt is Map) {
      var bytes = utf8.encode(jsonEncode(receipt)).length;
      for (final message in messages.reversed) {
        final text = OfflineChatText.project(message, roomKey);
        if (text == null) continue;
        final size = utf8.encode(jsonEncode(text)).length + 1;
        if (bytes + size > budget) continue;
        selected.add(text);
        bytes += size;
      }
    }
    return {
      'room_key': roomKey,
      'offline_text_grant': receipt,
      'messages': selected.reversed.toList(),
    };
  }

  bool _restoreTextDraft(Map<String, dynamic>? draft, {required bool offline}) {
    if (!_cache.isUnlocked ||
        (draft != null &&
            (draft['text'] is! String ||
                (draft['text'] as String).length > 5000))) {
      _cache.lock();
      _reject('草稿校验失败，私密内容已锁定，请重新在线登录。');
      setState(() => _timeLocked = true);
      return false;
    }
    // A persisted send attempt belongs to the room where it was initiated.
    // A plain local draft has no reply or media authority.
    if ((draft?['pending_attempt'] != null && draft?['room_key'] != _roomKey) ||
        (draft == null && _attempt != null)) {
      _attempt = null;
      _retryAsset = null;
      _attachmentRejection = null;
      _sendStatus = null;
      _text.clear();
      _draftLoaded = true;
      return true;
    }
    if (draft?['pending_attempt'] case final Map pending) {
      try {
        final ids = pending['attachment_ids'];
        if (pending['peer_user_id'] != widget.peerId ||
            pending['content'] != (draft!['text'] as String).trim() ||
            ids is! List ||
            ids.length > 1 ||
            ids.any((id) => id is! int || id <= 0)) {
          throw const FormatException('Invalid submission binding.');
        }
        final attempt = ChatSendAttempt(
          clientMessageId: pending['client_message_id'] as String,
          peerUserId: widget.peerId,
          content: pending['content'] as String,
          attachmentIds: ids.cast<int>(),
          replyToMessageId: pending['reply_to_message_id'] as int?,
        );
        if (_attempt != null &&
            (_attempt!.clientMessageId != attempt.clientMessageId ||
                !_attempt!.hasSamePayload(
                  peerUserId: attempt.peerUserId,
                  content: attempt.content,
                  attachmentIds: attempt.attachmentIds,
                  replyToMessageId: attempt.replyToMessageId,
                ))) {
          throw const FormatException('Submission changed.');
        }
        _attempt ??= attempt;
        _text.text = attempt.content;
        _retryAsset = attempt.attachmentIds.firstOrNull;
        _replyId = attempt.replyToMessageId;
        _replyLabel = _replyId == null ? null : '引用消息 #$_replyId';
        final rejection = pending['attachment_rejection'];
        _attachmentRejection = rejection is String ? rejection : null;
        _sendStatus = _attachmentRejection ?? '上次发送尚未完成，请使用原消息编号重试。';
      } catch (_) {
        _cache.lock();
        _reject('草稿发送编号校验失败，私密内容已锁定，请重新在线登录。');
        setState(() => _timeLocked = true);
        return false;
      }
    } else if (draft != null && draft.containsKey('pending_attempt')) {
      _cache.lock();
      _reject('草稿发送编号校验失败，私密内容已锁定，请重新在线登录。');
      setState(() => _timeLocked = true);
      return false;
    }
    if (draft != null && _text.text.isEmpty) {
      _text.text = draft['text'] as String;
      _draftStatus = offline ? '离线草稿只读，重新联网核验后才可编辑。' : '已恢复本人草稿，发送前请确认。';
    }
    _draftLoaded = true;
    return true;
  }

  void _ackPresented() {
    final session = _session;
    final epoch = _epoch;
    if (session == null || _offline || _error != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_current(session, epoch) ||
          ModalRoute.of(context)?.isCurrent != true ||
          _offline) {
        return;
      }
      final ids = _messages
          .where(
            (m) =>
                m['receiver_id'] == session.user?.id &&
                m['sender_id'] == widget.peerId &&
                m['is_read'] != true,
          )
          .map((m) => (m['id'] as num).toInt())
          .where(
            (id) => !_acknowledged.contains(id) && !_ackPending.contains(id),
          )
          .take(100)
          .toList();
      if (ids.isEmpty) return;
      _ackPending.addAll(ids);
      final response = await ref
          .read(apiClientProvider)
          .post(
            '/api/v1/messages/ack',
            body: {'peer_id': widget.peerId, 'message_ids': ids},
            options: Options(
              extra: {requestSessionGuardKey: () => _current(session, epoch)},
            ),
          );
      if (!_current(session, epoch)) return;
      _ackPending.removeAll(ids);
      if (response is NetworkSuccess<Map<String, dynamic>>) {
        _acknowledged.addAll(ids);
        ref.invalidate(conversationListProvider);
      } else if (response is NetworkFailure<Map<String, dynamic>> &&
          const {401, 403, 404}.contains(response.statusCode)) {
        _cache.revokeObject(_cacheKey);
        _reject('当前无法读取对话，请检查登录、连接与双方消息同意。');
      }
    });
  }

  Future<void> _voiceMemo() async {
    if (!V2ProductBuild.nativeVoiceMemoAvailable ||
        _busy ||
        _draftBusy ||
        !_attachmentControlsAvailable ||
        _attempt != null) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => VoiceMemoPanel(
        peerId: widget.peerId,
        onSend: (asset) async {
          return _send(asset: asset);
        },
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _load() async {
    if (_loading ||
        _loadingOlder ||
        _blockNeedsReadback ||
        !mounted ||
        !_foreground ||
        _sessionChanged ||
        _timeLocked) {
      return;
    }
    _loading = true;
    final epoch = _epoch;
    final cache = _cache;
    var revalidation = cache.onlineRevalidationEpoch;
    bool current(SessionState session) =>
        _current(session, epoch) &&
        revalidation == cache.onlineRevalidationEpoch;
    Future<bool> showOfflineText(SessionState session) async {
      if (!cache.enterOfflineForChatText(widget.peerId)) return false;
      // Close online-only content before waiting on the secure store.
      if (!_offline) {
        _evictImages();
        setState(() {
          _offline = true;
          _messages = [];
          _images = {};
          _previewImageId = null;
          _replyId = null;
          _replyLabel = null;
        });
      }
      final saved = await cache.readOfflineChatText(widget.peerId);
      if (!current(session) ||
          saved == null ||
          (_roomKey != null && _roomKey != saved.roomKey)) {
        return false;
      }
      _roomKey = saved.roomKey;
      _evictImages();
      _offlineExpiry?.cancel();
      _offlineExpiry = Timer(saved.remaining, () {
        if (_current(session, epoch) && _offline) {
          _expireOfflineReading();
        }
      });
      setState(() {
        _messages = saved.messages;
        _images = {};
        _previewImageId = null;
        _offline = true;
        _historyExpanded = false;
        _hasOlder = false;
        _historyError = null;
        _error = '离线只读。当前只显示已下载的本代文字消息。';
      });
      return true;
    }

    SessionState? started;
    try {
      final session = await ref.read(sessionProvider.future);
      started = session;
      if (!current(session)) return;
      if (!session.isLoggedIn) {
        _reject('当前无法读取对话，请检查登录、连接与双方消息同意。');
        return;
      }
      _session = session;
      final response = await ref
          .read(apiClientProvider)
          .get(
            '/api/v1/messages',
            query: {'peer_id': widget.peerId, 'limit': 100, 'latest': 1},
            cancelToken: _uploadCancellation,
            options: Options(
              extra: {requestSessionGuardKey: () => current(session)},
            ),
          );
      if (!current(session)) return;
      if (response is NetworkSuccess<Map<String, dynamic>> ||
          (response is NetworkFailure<Map<String, dynamic>> &&
              response.statusCode != null)) {
        cache.observeForegroundServerResponse();
      }
      if (response is! NetworkSuccess<Map<String, dynamic>>) {
        final transportUnavailable =
            response is NetworkFailure<Map<String, dynamic>> &&
            response.statusCode == null &&
            isTransportUnavailable(response.error);
        if (transportUnavailable && await showOfflineText(session)) return;
        if (!current(session)) return;
        if (transportUnavailable) {
          cache.revokeOfflineChatText(widget.peerId);
        } else if (response is NetworkFailure<Map<String, dynamic>> &&
            const {401, 403, 404}.contains(response.statusCode) &&
            (_roomKey != null || _messages.isNotEmpty)) {
          _invalidateRoomAuthority();
        } else {
          cache.revokeObject(_cacheKey);
        }
        _reject(
          '当前无法读取对话，请检查登录、连接与双方消息同意。',
          preserveAttempt:
              response is NetworkFailure<Map<String, dynamic>> &&
              (isTransportUnavailable(response.error) ||
                  response.statusCode == null ||
                  response.statusCode! >= 500 ||
                  response.statusCode == 408 ||
                  response.statusCode == 429),
        );
        return;
      }
      cache.revokeOfflineChatText(widget.peerId);
      final items = (response.data['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      if (_changedRoom(response.data)) {
        _reloadForNewRoom();
        return;
      }
      _roomKey = response.data['room_key'] as String?;
      _offlineExpiry?.cancel();
      // Stop using offline grants as soon as a current read succeeds, even
      // while downloads for that read are still pending.
      if (cache.isOffline) {
        cache.beginOnlineRevalidation();
        revalidation = cache.onlineRevalidationEpoch;
      }
      if (_offline) {
        _evictImages();
        setState(() {
          _messages = [];
          _images = {};
          _previewImageId = null;
        });
      }
      final keepHistory = _historyExpanded && items.isNotEmpty;
      final additions = <Map<String, dynamic>>[];
      if (keepHistory && _messages.isNotEmpty) {
        var cursor = (_messages.last['id'] as num).toInt();
        final newestWindowStart = (items.first['id'] as num).toInt();
        // A burst can move the live window beyond the loaded tail. Bridge that
        // gap with ascending pages rather than discarding the expanded history.
        while (cursor < newestWindowStart) {
          final delta = await ref
              .read(apiClientProvider)
              .get(
                '/api/v1/messages',
                query: {
                  'peer_id': widget.peerId,
                  'after_id': cursor,
                  'limit': 100,
                },
                cancelToken: _uploadCancellation,
                options: Options(
                  extra: {requestSessionGuardKey: () => current(session)},
                ),
              );
          if (!current(session)) return;
          if (delta is! NetworkSuccess<Map<String, dynamic>>) {
            if (delta is NetworkFailure<Map<String, dynamic>> &&
                const {401, 403, 404}.contains(delta.statusCode)) {
              _cache.revokeObject(_cacheKey);
              _reject('当前无法读取对话，请检查登录、连接与双方消息同意。');
            } else {
              setState(() => _error = '新消息加载未完成，请刷新重试。');
            }
            return;
          }
          if (_changedRoom(delta.data)) {
            _reloadForNewRoom();
            return;
          }
          final page = (delta.data['items'] as List? ?? [])
              .whereType<Map<String, dynamic>>()
              .where((item) => (item['id'] as num).toInt() > cursor)
              .toList();
          if (page.isEmpty) {
            setState(() => _error = '新消息加载未完成，请刷新重试。');
            return;
          }
          additions.addAll(page);
          cursor = (page.last['id'] as num).toInt();
        }
      }
      final fresh = _mergeMessages(additions, items);
      final visible = keepHistory ? _mergeMessages(_messages, fresh) : fresh;
      // The current history response authorizes the text lease independently
      // of subsequent media downloads. A transport loss during those downloads
      // must not discard the fresh text or expose previously decoded images.
      final saved = await cache.saveAuthorizedChatText(
        widget.peerId,
        _offlineSnapshot(visible, response.data['offline_text_grant']),
        expectedAccountId: session.user?.id,
        isCurrent: () => current(session),
      );
      if (!current(session)) return;
      _hadTrustedCache = saved;
      if (!saved || !cache.isUnlocked) {
        _reject('可信登录或加密保存未能核验，私密内容已锁定，请重新在线登录。');
        setState(() => _timeLocked = true);
        return;
      }
      final Map<int, Uint8List> freshImages;
      try {
        freshImages = await _messageImages(fresh, session, epoch);
      } catch (error) {
        if (current(session) &&
            isTransportUnavailable(error) &&
            await showOfflineText(session)) {
          return;
        }
        rethrow;
      }
      if (!current(session)) return;
      final images = keepHistory ? {..._images, ...freshImages} : freshImages;
      if (!_draftLoaded) {
        final draft = await _cache.readAfterCurrentAuthorization(
          _draftKey,
          expectedAccountId: session.user!.id,
          isCurrent: () => current(session),
        );
        if (!current(session)) return;
        if (!_restoreTextDraft(draft, offline: false)) return;
      }
      _evictImages(retaining: images);
      setState(() {
        _messages = visible;
        // The field is additive. Older servers still reauthorize at upload/send.
        _canSendAttachments = response.data['can_send_attachments'] != false;
        _images = images;
        if (!images.containsKey(_previewImageId)) _previewImageId = null;
        if (!keepHistory) {
          _historyExpanded = false;
          _hasOlder = response.data['has_more'] as bool? ?? items.length == 100;
        }
        // A newest-window read cannot acknowledge an unread older page.
        if (!_hasOlder) _historyError = null;
        _error = null;
        _offline = false;
        // A current read may observe this message while its POST response is
        // still pending. Keep the attempt until that POST (or its same-key
        // retry) acknowledges it; a later timeout must not create a new key
        // for the unchanged draft.
      });
      _ackPresented();
      if (current(session) &&
          _socket == null &&
          session.accessToken?.isNotEmpty == true) {
        _socket = ref
            .read(chatSocketDataSourceProvider)
            .observe('${widget.peerId}')
            .listen(
              (_) {
                if (_current(session, epoch) && !_offline && !_timeLocked) {
                  _load();
                }
              },
              onError: (_) {},
              onDone: () {
                // A terminal old-generation callback must not erase a new handle.
                if (_current(session, epoch)) _socket = null;
              },
            );
      }
    } catch (_) {
      if (started != null && current(started)) {
        cache.revokeOfflineChatText(widget.peerId);
        _reject('当前无法读取消息或附件，请检查登录、连接与双方消息同意。');
      }
    } finally {
      if (epoch == _epoch) {
        _loading = false;
        if (mounted &&
            _offline &&
            !cache.isOffline &&
            revalidation != cache.onlineRevalidationEpoch) {
          _reject('网络已恢复，正在重新验证对话。', preserveAttempt: true);
          _offline = false;
          unawaited(_load());
        }
        final queued = _queuedHistoryEpoch;
        _queuedHistoryEpoch = null;
        if (queued == epoch && started != null && current(started)) {
          unawaited(_loadOlder());
        }
      }
    }
  }

  Future<void> _confirmBlock() async {
    final session = _session;
    final epoch = _epoch;
    if (session == null ||
        !_current(session, epoch) ||
        !_writeControlsAvailable ||
        _busy ||
        _draftBusy ||
        _blockBusy) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('拉黑这个账号？'),
        content: const Text('拉黑会停止双方交流并撤销当前分享权限。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认拉黑'),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !_current(session, epoch) ||
        !_writeControlsAvailable ||
        _busy ||
        _draftBusy) {
      return;
    }
    _blockNeedsReadback = true;
    _cache.revokeObject(_cacheKey);
    _reject('正在核对拉黑结果。');
    await _resolveBlock(session, submit: true);
  }

  Future<void> _resolveBlock(
    SessionState session, {
    required bool submit,
  }) async {
    final epoch = _epoch;
    final peerEpoch = _peerEpoch;
    if (_blockBusy || !_blockNeedsReadback || !_current(session, epoch)) return;
    setState(() => _blockBusy = true);
    final api = ref.read(apiClientProvider);
    final options = Options(
      headers: {'X-Source-Page': 'live_chat'},
      extra: {requestSessionGuardKey: () => _current(session, epoch)},
    );
    try {
      if (submit) {
        final response = await api.post(
          '/api/v1/moderation/blocks',
          body: {'blocked_user_id': widget.peerId, 'reason_code': 'chat_menu'},
          cancelToken: _uploadCancellation,
          options: options,
        );
        if (!_current(session, epoch)) return;
        if (response is NetworkSuccess<Map<String, dynamic>> &&
            response.data['block'] is Map &&
            response.data['block']['blocked_user_id'] == widget.peerId) {
          _finishBlock();
          return;
        }
      }
      final response = await api.get(
        '/api/v1/moderation/blocks',
        cancelToken: _uploadCancellation,
        options: options,
      );
      if (!_current(session, epoch)) return;
      if (response is NetworkSuccess<Map<String, dynamic>> &&
          response.data['items'] is List) {
        final items = response.data['items'] as List;
        if (items.any(
          (item) => item is Map && item['blocked_user_id'] == widget.peerId,
        )) {
          _finishBlock();
        } else {
          setState(() {
            _blockNeedsReadback = false;
            _error = '服务器当前没有该拉黑记录。';
          });
          unawaited(_load());
        }
        return;
      }
      setState(() => _error = '拉黑结果尚未确认，请先核对服务器记录。');
    } catch (_) {
      if (_current(session, epoch)) {
        setState(() => _error = '拉黑结果尚未确认，请先核对服务器记录。');
      }
    } finally {
      if (mounted && peerEpoch == _peerEpoch) {
        setState(() => _blockBusy = false);
      }
    }
  }

  void _finishBlock() {
    _blockNeedsReadback = false;
    _cache.revokeObject(_cacheKey);
    _cache.revokeObject(_draftKey);
    ref.read(relationshipAuthorityEpochProvider.notifier).invalidate();
    _reject('已拉黑，当前无法读取或继续此对话。');
  }

  List<Map<String, dynamic>> _mergeMessages(
    List<Map<String, dynamic>> older,
    List<Map<String, dynamic>> newer,
  ) {
    final byId = <int, Map<String, dynamic>>{
      for (final message in [...older, ...newer])
        (message['id'] as num).toInt(): message,
    };
    return byId.values.toList()
      ..sort((a, b) => (a['id'] as num).compareTo(b['id'] as num));
  }

  Future<Map<int, Uint8List>> _messageImages(
    List<Map<String, dynamic>> messages,
    SessionState session,
    int epoch,
  ) async {
    final images = <int, Uint8List>{};
    for (final message in messages) {
      for (final attachment in (message['attachments'] as List? ?? [])) {
        final asset = attachment['media_asset'];
        if (asset is! Map || asset['media_type'] != 'image') continue;
        final id = (asset['id'] as num).toInt();
        if (images.containsKey(id)) continue;
        final data = await ref
            .read(dioProvider)
            .get<List<int>>(
              '/api/v1/media/$id/content',
              cancelToken: _uploadCancellation,
              options: Options(
                responseType: ResponseType.bytes,
                extra: {requestSessionGuardKey: () => _current(session, epoch)},
              ),
            );
        if (!_current(session, epoch)) return {};
        images[id] = Uint8List.fromList(data.data ?? []);
      }
    }
    return images;
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasOlder || _offline || _messages.isEmpty) {
      return;
    }
    final session = _session;
    final epoch = _epoch;
    if (session == null || !_current(session, epoch)) return;
    if (_loading) {
      // Coalesce repeated taps while the live window finishes refreshing.
      _queuedHistoryEpoch = epoch;
      return;
    }
    _queuedHistoryEpoch = null;
    final before = (_messages.first['id'] as num).toInt();
    setState(() {
      _loadingOlder = true;
      _historyError = null;
    });
    try {
      final response = await ref
          .read(apiClientProvider)
          .get(
            '/api/v1/messages',
            query: {
              'peer_id': widget.peerId,
              'before_id': before,
              'limit': 100,
            },
            cancelToken: _uploadCancellation,
            options: Options(
              extra: {requestSessionGuardKey: () => _current(session, epoch)},
            ),
          );
      if (!_current(session, epoch)) return;
      if (response is! NetworkSuccess<Map<String, dynamic>>) {
        if (response is NetworkFailure<Map<String, dynamic>> &&
            const {401, 403, 404}.contains(response.statusCode)) {
          _cache.revokeObject(_cacheKey);
          _reject('当前无法读取对话，请检查登录、连接与双方消息同意。');
        } else {
          setState(() => _historyError = '较早消息加载失败，请重试。');
        }
        return;
      }
      if (_changedRoom(response.data)) {
        _reloadForNewRoom();
        return;
      }
      final items = (response.data['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .where((item) => (item['id'] as num).toInt() < before)
          .toList();
      final images = await _messageImages(items, session, epoch);
      if (!_current(session, epoch)) return;
      setState(() {
        _messages = _mergeMessages(items, _messages);
        _images = {...images, ..._images};
        _historyExpanded = true;
        _hasOlder =
            items.isNotEmpty &&
            (response.data['has_more'] as bool? ?? items.length == 100);
      });
      _ackPresented();
    } catch (error) {
      if (!_current(session, epoch)) return;
      if (error is DioException &&
          const {401, 403, 404}.contains(error.response?.statusCode)) {
        _cache.revokeObject(_cacheKey);
        _reject('当前无法读取消息或附件，请重新验证当前权限。');
      } else {
        setState(() => _historyError = '较早消息加载失败，请重试。');
      }
    } finally {
      if (_current(session, epoch)) setState(() => _loadingOlder = false);
    }
  }

  Future<void> _saveDraft({bool clear = false}) async {
    if (_busy || _draftBusy || !_draftLoaded || _offline || _attempt != null) {
      return;
    }
    final session = _session;
    final epoch = _epoch;
    if (session == null || !_current(session, epoch)) return;
    final text = _text.text;
    if (text.length > 5000) {
      setState(() => _draftStatus = '草稿最多保存5000个字符。');
      return;
    }
    setState(() => _draftBusy = true);
    try {
      if (clear || text.isEmpty) {
        if (!await _cache.removeObject(_draftKey)) {
          throw StateError('Draft clear was superseded.');
        }
        if (!_current(session, epoch)) return;
        setState(() {
          _text.clear();
          _draftStatus = '本机草稿已清除。';
        });
      } else {
        final saved = await _cache.saveAuthorized(
          _draftKey,
          {'text': text},
          expectedAccountId: session.user!.id,
          isCurrent: () => _current(session, epoch) && _text.text == text,
        );
        if (!_current(session, epoch)) return;
        if (!saved && !_cache.isUnlocked) {
          _reject('草稿保存未能核验，私密内容已锁定，请重新在线登录。');
          setState(() => _timeLocked = true);
          return;
        }
        setState(
          () => _draftStatus = saved ? '草稿已加密保存在本机，尚未发送。' : '草稿保存未完成，请重新核验后重试。',
        );
      }
    } catch (_) {
      if (_current(session, epoch)) {
        setState(() => _draftStatus = '草稿处理未完成，请重试。');
      }
    } finally {
      if (_current(session, epoch)) setState(() => _draftBusy = false);
    }
  }

  Future<bool> _canStartSubmission(SessionState session, int epoch) async {
    if (_attempt != null || _draftLoaded) return true;
    final indexed = await _cache.hasIndexedObject(
      _draftKey,
      expectedAccountId: session.user!.id,
    );
    if (!_current(session, epoch)) return false;
    if (indexed != false) {
      setState(() => _sendStatus = '请等待当前会话与已存草稿核验后再发送。');
      return false;
    }
    return true;
  }

  Future<bool> _post(SessionState session, int epoch, {int? asset}) async {
    if (!_current(session, epoch) || _offline) return false;
    if (asset != null &&
        _attempt != null &&
        !_attempt!.attachmentIds.contains(asset)) {
      setState(() => _sendStatus = '已有未确认消息，请先使用原消息编号重试。');
      return false;
    }
    if (!await _canStartSubmission(session, epoch) ||
        !_current(session, epoch)) {
      return false;
    }
    if (_offline) return false;
    // An unconfirmed POST owns its immutable payload and idempotency key.
    // A changed controller value must never replace that logical attempt.
    final attempt =
        _attempt ??
        ChatSendAttempt.create(
          peerUserId: widget.peerId,
          content: _text.text.trim(),
          attachmentIds: asset == null ? <int>[] : [asset],
          replyToMessageId: _replyId,
        );
    if (attempt.content.isEmpty && attempt.attachmentIds.isEmpty) return false;
    if (attempt.content.length > 5000) {
      setState(() => _sendStatus = '消息最多5000个字符，尚未发送。');
      return false;
    }
    if (_attempt == null) {
      _attachmentRejection = null;
      final saved = await _saveAttempt(session, epoch, attempt);
      if (!_current(session, epoch)) return false;
      if (!saved) {
        if (!_cache.isUnlocked) {
          _reject('本机发送回执保存失败，消息尚未发送；请重新登录。');
          setState(() => _timeLocked = true);
        } else {
          setState(() => _sendStatus = '本机发送回执保存未完成，消息尚未发送，请重试。');
        }
        return false;
      }
    }
    _attempt = attempt;
    _retryAsset = attempt.attachmentIds.firstOrNull;
    if (_offline) return false;
    // Keep a ready upload retryable until its immutable message attempt owns it.
    if (asset != null &&
        _readyMediaAsset == asset &&
        attempt.attachmentIds.contains(asset)) {
      _removePendingMedia();
    }
    setState(() => _sendStatus = '发送中，等待服务器确认');
    final result = await ref
        .read(apiClientProvider)
        .post(
          '/api/v1/messages',
          cancelToken: _uploadCancellation,
          options: Options(
            extra: {requestSessionGuardKey: () => _current(session, epoch)},
          ),
          body: {
            'receiver_id': attempt.peerUserId,
            'content': attempt.content,
            'client_message_id': attempt.clientMessageId,
            if (_roomKey != null) 'expected_room_key': _roomKey,
            if (attempt.replyToMessageId != null)
              'reply_to_message_id': attempt.replyToMessageId,
            if (attempt.attachmentIds.isNotEmpty)
              'attachment_ids': attempt.attachmentIds,
          },
        );
    if (!_current(session, epoch)) return false;
    if (result is! NetworkSuccess<Map<String, dynamic>>) {
      if (result is NetworkFailure<Map<String, dynamic>> &&
          result.statusCode == 409 &&
          result.code == ChatSendFailure.payloadMismatchCode) {
        _showPayloadMismatch();
        return false;
      }
      if (result is NetworkFailure<Map<String, dynamic>> &&
          attempt.attachmentIds.isNotEmpty) {
        final status = result.statusCode;
        if (status == 409 && result.code == 'attachment_not_ready') {
          setState(() => _sendStatus = '附件仍在处理。处理完成后可按原编号重试。');
          return false;
        }
        if (status != null &&
            status >= 400 &&
            status < 500 &&
            !const {401, 403, 404, 408, 429}.contains(status)) {
          await _recordAttachmentRejection(
            session,
            epoch,
            attempt,
            result.code,
          );
          return false;
        }
      }
      final unknown =
          result is NetworkFailure<Map<String, dynamic>> &&
          (result.statusCode == null ||
              result.statusCode! >= 500 ||
              result.statusCode == 408 ||
              result.statusCode == 429);
      if (result is NetworkFailure<Map<String, dynamic>> &&
          const {401, 403, 404}.contains(result.statusCode)) {
        _cache.revokeObject(_cacheKey);
      }
      _reject('发送未完成，服务器未授权或当前会话已失效。', preserveAttempt: unknown);
      setState(
        () => _sendStatus = unknown
            ? '发送结果尚未确认，请按重试；将使用同一个消息编号。'
            : '服务器拒绝了此消息，请重新验证当前权限。',
      );
      return false;
    }
    if (result.data['client_message_id'] != attempt.clientMessageId ||
        result.data['id'] is! num) {
      _reject('服务器确认身份不符，不能标记已发送；请按原编号重试。', preserveAttempt: true);
      return false;
    }
    return _acknowledgeConfirmedSend(session, epoch);
  }

  Future<bool> _saveAttempt(
    SessionState session,
    int epoch,
    ChatSendAttempt attempt, {
    String? attachmentRejection,
  }) => _cache.saveAuthorized(
    _draftKey,
    {
      'text': attempt.content,
      'room_key': _roomKey,
      'pending_attempt': {
        'client_message_id': attempt.clientMessageId,
        'peer_user_id': attempt.peerUserId,
        'content': attempt.content,
        'attachment_ids': attempt.attachmentIds.toList(),
        if (attempt.replyToMessageId != null)
          'reply_to_message_id': attempt.replyToMessageId,
        if (attachmentRejection != null)
          'attachment_rejection': attachmentRejection,
      },
    },
    expectedAccountId: session.user!.id,
    isCurrent: () => _current(session, epoch) && !_offline,
  );

  Future<void> _recordAttachmentRejection(
    SessionState session,
    int epoch,
    ChatSendAttempt attempt,
    String? code,
  ) async {
    final message = switch (code) {
      'fixture_text_only' => '当前对话仅支持文字消息。附件未发送。',
      'attachment_unavailable' => '此附件不可用，未发送。',
      'private_attachment_required' => '此附件不符合私密聊天要求，未发送。',
      'reply_unavailable' => '引用的消息已不可用，附件未发送。',
      _ => '服务器拒绝了本次附件，未发送。',
    };
    setState(() {
      _attachmentRejection = message;
      _sendStatus = message;
      if (code == 'fixture_text_only') _canSendAttachments = false;
    });
    try {
      if (await _saveAttempt(
        session,
        epoch,
        attempt,
        attachmentRejection: message,
      )) {
        return;
      }
    } catch (_) {
      // The on-screen operation stays rejected. Discard also checks the store.
    }
    if (_current(session, epoch)) {
      setState(() => _sendStatus = '$message 请取消本次发送以清理本机记录。');
    }
  }

  Future<void> _discardRejectedAttachment() async {
    final session = _session;
    final attempt = _attempt;
    final epoch = _epoch;
    if (session == null ||
        attempt == null ||
        _attachmentRejection == null ||
        !_current(session, epoch) ||
        !_writeControlsAvailable ||
        _busy ||
        _draftBusy) {
      return;
    }
    setState(() => _draftBusy = true);
    try {
      final saved = attempt.content.isEmpty
          ? await _cache.removeObject(_draftKey)
          : await _cache.saveAuthorized(
              _draftKey,
              {'text': attempt.content},
              expectedAccountId: session.user!.id,
              isCurrent: () => _current(session, epoch) && !_offline,
            );
      if (!_current(session, epoch)) return;
      if (!saved) throw StateError('Rejected attempt cleanup not confirmed');
      setState(() {
        _attempt = null;
        _retryAsset = null;
        _attachmentRejection = null;
        _replyId = null;
        _replyLabel = null;
        _text.text = attempt.content;
        _draftLoaded = true;
        _sendStatus = '已取消本次附件发送，可以继续发送文字。';
      });
    } catch (_) {
      if (_current(session, epoch)) {
        setState(() => _sendStatus = '本机记录清理未完成，请重试取消。');
      }
    } finally {
      if (_current(session, epoch)) setState(() => _draftBusy = false);
    }
  }

  Future<void> _retryUnconfirmedMessage() async {
    final session = _session;
    final attempt = _attempt;
    final epoch = _epoch;
    if (session == null ||
        attempt == null ||
        !_current(session, epoch) ||
        _busy ||
        _retryRead != null ||
        _draftBusy ||
        _offline ||
        _attachmentRejection != null ||
        _blockNeedsReadback) {
      return;
    }
    final operation = Object();
    final peerEpoch = _peerEpoch;
    bool current() =>
        _current(session, epoch) &&
        _peerEpoch == peerEpoch &&
        !_offline &&
        !_blockNeedsReadback &&
        identical(_retryRead, operation) &&
        identical(_attempt, attempt);
    setState(() => _retryRead = operation);
    try {
      // This GET is independent of the history and polling readers. Their
      // cached projection cannot authorize the retry.
      final readback = await ref
          .read(apiClientProvider)
          .get(
            '/api/v1/messages',
            query: {'peer_id': attempt.peerUserId, 'latest': 1, 'limit': 100},
            cancelToken: _uploadCancellation,
            options: Options(
              headers: {'Cache-Control': 'no-cache, no-store'},
              extra: {requestSessionGuardKey: current},
            ),
          );
      if (!current()) return;
      if (readback is! NetworkSuccess<Map<String, dynamic>> ||
          readback.data['items'] is! List ||
          (readback.data['items'] as List).any((row) => row is! Map)) {
        if (readback is NetworkFailure<Map<String, dynamic>> &&
            const {401, 403, 404}.contains(readback.statusCode)) {
          _cache.revokeObject(_cacheKey);
          _reject('当前无法核对对话权限。', preserveAttempt: true);
          _text.clear();
        }
        _showRetryReadFailed();
        return;
      }
      if (_changedRoom(readback.data)) {
        _reloadForNewRoom();
        return;
      }
      final items = (readback.data['items'] as List).cast<Map>();
      setState(() {
        _retryReadFailed = false;
        _busy = true;
      });
      final matches = items.where(
        (row) =>
            row['client_message_id'] == attempt.clientMessageId &&
            row['sender_id'] == session.user?.id,
      );
      if (matches.isNotEmpty) {
        if (matches.length == 1 &&
            _matchesAttemptPayload(matches.single, attempt)) {
          await _acknowledgeConfirmedSend(session, epoch);
        } else {
          _showPayloadMismatch();
        }
        return;
      }
      // An older commit may be outside this window. An explicit retry still
      // uses the original immutable key and the server's deduplication.
      await _post(session, epoch, asset: _retryAsset);
    } catch (_) {
      if (current()) _showRetryReadFailed();
    } finally {
      if (mounted && identical(_retryRead, operation)) {
        setState(() {
          _retryRead = null;
          if (_current(session, epoch)) _busy = false;
        });
      }
    }
  }

  bool _matchesAttemptPayload(Map row, ChatSendAttempt attempt) {
    final receiver = row['receiver_id'];
    final content = row['content'];
    final reply = row['reply_to_message_id'];
    final attachments = row['attachments'];
    if (row['id'] is! int ||
        receiver is! int ||
        content is! String ||
        !row.containsKey('reply_to_message_id') ||
        (reply != null && reply is! int) ||
        attachments is! List) {
      return false;
    }

    final ids = <int>[];
    for (final attachment in attachments) {
      final asset = attachment is Map ? attachment['media_asset'] : null;
      final id = asset is Map ? asset['id'] : null;
      if (id is! int) return false;
      ids.add(id);
    }
    return attempt.hasSamePayload(
      peerUserId: receiver,
      content: content,
      replyToMessageId: reply as int?,
      attachmentIds: ids,
    );
  }

  void _showPayloadMismatch() {
    setState(() {
      _retryReadFailed = true;
      _sendStatus = '原消息编号对应的内容不一致，发送结果尚未确认。';
    });
  }

  void _showRetryReadFailed() {
    setState(() {
      _retryReadFailed = true;
      _sendStatus = '发送结果尚未确认，请重新核对服务器。';
    });
  }

  Future<bool> _acknowledgeConfirmedSend(
    SessionState session,
    int epoch,
  ) async {
    _attempt = null;
    _retryAsset = null;
    _attachmentRejection = null;
    setState(() {
      _sendStatus = '消息已确认发送';
      _replyId = null;
      _replyLabel = null;
    });
    _text.clear();
    try {
      if (!await _cache.removeObject(_draftKey)) {
        throw StateError('Confirmed draft cleanup was superseded.');
      }
    } catch (_) {
      if (!_current(session, epoch)) return true;
      _cache.lock();
      _reject('消息已确认，但本机草稿清理未完成；请重新登录后重试清理。');
      setState(() {
        _timeLocked = true;
        _sendStatus = '服务器已确认此消息';
      });
      return true;
    }
    if (!_current(session, epoch)) return true;
    _draftStatus = null;
    await _load();
    return true;
  }

  Future<bool> _send({int? asset}) async {
    if (_busy ||
        _draftBusy ||
        !mounted ||
        !_writeControlsAvailable ||
        (asset != null && !_attachmentControlsAvailable) ||
        !_foreground ||
        _sessionChanged ||
        _timeLocked) {
      return false;
    }
    final session = ref.read(sessionProvider).asData?.value;
    if (session == null || !session.isLoggedIn) {
      _reject('发送未完成，服务器未授权或当前会话已失效。');
      return false;
    }
    _session = session;
    final epoch = _epoch;
    setState(() => _busy = true);
    try {
      return await _post(session, epoch, asset: asset);
    } catch (_) {
      if (_current(session, epoch)) {
        setState(() {
          _sendStatus = '发送结果尚未确认，请按重试；将使用同一个消息编号。';
        });
      }
    } finally {
      if (_current(session, epoch)) setState(() => _busy = false);
    }
    return false;
  }

  Future<void> _picture() => _attachment(ChatAttachmentKind.image);
  Future<void> _video() => _attachment(ChatAttachmentKind.video);

  void _removePendingMedia() {
    if (_draftBusy) return;
    setState(() {
      _pendingMedia = null;
      _pendingMediaRoom = null;
      _pendingMediaKind = null;
      _readyMediaAsset = null;
      _uploadStatus = null;
    });
  }

  Future<void> _attachment(
    ChatAttachmentKind kind, {
    bool retry = false,
  }) async {
    if (_busy ||
        _draftBusy ||
        _attempt != null ||
        !mounted ||
        !_foreground ||
        !_attachmentControlsAvailable ||
        _sessionChanged ||
        _timeLocked) {
      return;
    }
    final session = ref.read(sessionProvider).asData?.value;
    if (session == null || !session.isLoggedIn) {
      _reject('请先登录后再发送附件。');
      return;
    }
    _session = session;
    var epoch = _epoch;
    final peerEpoch = _peerEpoch;
    final selectionRoom = retry ? _pendingMediaRoom : _roomKey;
    setState(() => _busy = true);
    try {
      if (!await _canStartSubmission(session, epoch) ||
          !_current(session, epoch)) {
        return;
      }
      final gateway = ref.read(liveChatMediaGatewayProvider);
      ChatPickedMedia? picked;
      if (retry) {
        picked = _pendingMediaKind == kind ? _pendingMedia : null;
      } else {
        _picking = true;
        picked = await gateway.pick(kind);
        if (peerEpoch == _peerEpoch) _picking = false;
      }
      if (!mounted ||
          peerEpoch != _peerEpoch ||
          !_foreground ||
          _sessionChanged ||
          _timeLocked ||
          !identical(ref.read(sessionProvider).asData?.value, session) ||
          picked == null ||
          _roomKey != selectionRoom) {
        return;
      }
      // A native picker crosses pause/resume. Obtain a fresh current read for
      // both an initial upload and an explicit retry of the selected file.
      epoch = _epoch;
      setState(() {
        _pendingMedia = picked;
        _pendingMediaRoom = selectionRoom;
        _pendingMediaKind = kind;
        if (!retry) _readyMediaAsset = null;
        _uploadStatus = '正在准备${kind.label}…';
      });
      final check = await ref
          .read(apiClientProvider)
          .get(
            '/api/v1/messages',
            query: {'peer_id': widget.peerId, 'limit': 1},
            cancelToken: _uploadCancellation,
            options: Options(
              extra: {requestSessionGuardKey: () => _current(session, epoch)},
            ),
          );
      if (!_current(session, epoch)) return;
      if (check is! NetworkSuccess<Map<String, dynamic>>) {
        if (check is NetworkFailure<Map<String, dynamic>> &&
            const {401, 403, 404}.contains(check.statusCode)) {
          _cache.revokeObject(_cacheKey);
          _reject('当前无法发送附件，请检查登录与双方消息同意。');
        } else {
          setState(() => _uploadStatus = '暂时无法发送附件，选择和输入已保留，请重试。');
        }
        return;
      }
      if (check.data['room_key'] != selectionRoom ||
          _roomKey != selectionRoom) {
        _reloadForNewRoom();
        return;
      }
      if (_offline) return;
      if (check.data['can_send_attachments'] == false) {
        _removePendingMedia();
        setState(() => _canSendAttachments = false);
        return;
      }
      // The picker invalidates the draft grant on pause. Its current peer
      // read also authorizes restoring that draft, even while full history
      // and image loading are still in flight.
      if (!_draftLoaded) {
        final draft = await _cache.readAfterCurrentAuthorization(
          _draftKey,
          expectedAccountId: session.user!.id,
          isCurrent: () => _current(session, epoch),
        );
        if (!_current(session, epoch)) return;
        if (!_restoreTextDraft(draft, offline: false)) return;
        // An older unconfirmed submission must keep its original payload.
        if (_attempt != null) return;
      }
      setState(() => _busy = true);
      var assetId = _readyMediaAsset;
      if (assetId == null) {
        if (gateway is! SessionBoundChatMediaGateway) {
          throw StateError('Attachment session binding unavailable');
        }
        setState(() => _uploadStatus = '正在上传${kind.label}，请稍候…');
        final uploaded = await gateway.uploadForSession(
          kind,
          picked,
          isCurrent: () => _current(session, epoch),
          cancelToken: _uploadCancellation,
        );
        if (!_current(session, epoch)) return;
        if (uploaded.assetId == null || uploaded.status != 'ready') {
          throw StateError('Attachment not ready');
        }
        assetId = uploaded.assetId!;
        _readyMediaAsset = assetId;
        _uploadStatus = '附件已上传，等待发送确认。';
      }
      if (_offline) {
        setState(() => _uploadStatus = '附件已上传，联网后请重试发送。');
        return;
      }
      await _post(session, epoch, asset: assetId);
    } catch (error) {
      if (!_current(session, epoch)) return;
      final status = error is ChatMediaGatewayException
          ? error.statusCode
          : error is DioException
          ? error.response?.statusCode
          : null;
      if (const {401, 403, 404}.contains(status)) {
        _cache.revokeObject(_cacheKey);
        _reject('当前无法发送附件，请检查登录与双方消息同意。');
      } else if (_attempt == null &&
          (status == 409 ||
              (status == 422 && _pendingMedia?.clientUploadId != null))) {
        _removePendingMedia();
        setState(() => _uploadStatus = '此次上传已失效，请重新选择附件。');
      } else if (_attempt != null) {
        setState(() => _sendStatus = '发送结果尚未确认，请重试发送。');
      } else {
        setState(() => _uploadStatus = '附件上传或处理未完成，聊天和输入已保留，请重试或移除附件。');
      }
    } finally {
      if (peerEpoch == _peerEpoch) _picking = false;
      if (_current(session, epoch)) setState(() => _busy = false);
    }
  }

  Future<void> _call(String mode) async {
    if (!V2ProductBuild.liveRtcAvailable) return;
    final session = ref.read(sessionProvider).asData?.value;
    if (session == null ||
        !session.isLoggedIn ||
        _busy ||
        _draftBusy ||
        !_writeControlsAvailable ||
        _timeLocked ||
        _sessionChanged) {
      return;
    }
    final epoch = _epoch;
    setState(() => _busy = true);
    try {
      final call = await ref
          .read(rtcRemoteDataSourceProvider)
          .createCall(peerUserId: widget.peerId, mode: mode);
      if (!mounted || !_current(session, epoch)) return;
      final route = call.isTerminal
          ? AppRouteNames.rtcCallResult
          : AppRouteNames.rtcCall;
      await context.push('$route/${call.id}');
    } catch (_) {
      if (_current(session, epoch)) {
        setState(() => _error = '当前无法通话，请检查双方连接、消息同意及账号状态。');
      }
    } finally {
      if (_current(session, epoch)) setState(() => _busy = false);
    }
  }

  void _openVideo(int assetId) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrivateVideoPlayer(assetId: assetId),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('关闭'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(relationshipAuthorityEpochProvider, (_, next) {
      _cache.revokeObject(_cacheKey);
      _reject('授权已变化，请联网重新验证。');
    });
    ref.listen(sessionProvider, (previous, next) {
      if (_session != null && !identical(_session, next.asData?.value)) {
        _cancelSocket();
        _offlineExpiry?.cancel();
        _evictImages();
        setState(() {
          _epoch++;
          _uploadCancellation.cancel('Request session invalidated');
          _uploadCancellation = CancelToken();
          _session = null;
          _sessionChanged = true;
          _retryRead = null;
          _retryReadFailed = false;
          _attachmentRejection = null;
          _attempt = null;
          _retryAsset = null;
          _sendStatus = null;
          _messages = [];
          _images = {};
          _previewImageId = null;
          _loading = false;
          _loadingOlder = false;
          _hasOlder = false;
          _historyExpanded = false;
          _historyError = null;
          _pendingMedia = null;
          _pendingMediaRoom = null;
          _pendingMediaKind = null;
          _readyMediaAsset = null;
          _uploadStatus = null;
          _busy = false;
          _text.clear();
          _error = '账号已变化，请重新打开对话。';
        });
      }
    });
    if (!_foreground || _sessionChanged || _timeLocked) {
      return Scaffold(
        appBar: AppBar(title: const Text('会话已锁定')),
        body: Center(child: Text(_error ?? '请从当前账号重新打开')),
      );
    }
    final preview = _images[_previewImageId];
    if (preview != null) {
      // Keep the preview in this page's authority/lifecycle. Clearing the
      // conversation also removes the full image, without a detached route.
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) setState(() => _previewImageId = null);
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('图片预览'),
            leading: IconButton(
              tooltip: '返回对话',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => _previewImageId = null),
            ),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) => InteractiveViewer(
              maxScale: 5,
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: Image.memory(preview, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      );
    }
    return AppScaffold(
      backdrop: UiS3Backdrop.quiet,
      useSafeArea: false,
      contentPadding: EdgeInsets.zero,
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: '拉黑账号',
            onPressed:
                _writeControlsAvailable &&
                    !_blockBusy &&
                    !_busy &&
                    !_draftBusy &&
                    _draftLoaded
                ? _confirmBlock
                : null,
            icon: const Icon(Icons.block),
          ),
        ],
        title: Row(
          children: [
            if (_error == null && !_offline)
              AuthenticatedAvatar(
                ownerId: widget.peerId,
                refreshKey: (_epoch, _avatarRefresh),
                size: 32,
              ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text('对话', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: '搜索当前会话',
                icon: const Icon(Icons.search),
                onPressed: _offline || _error != null
                    ? null
                    : () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ConversationSearchPage(peerId: widget.peerId),
                          ),
                        );
                        if (mounted) await _load();
                      },
              ),
              if (V2ProductBuild.nativeVoiceMemoAvailable)
                IconButton(
                  tooltip: '语音留言',
                  icon: const Icon(Icons.mic_none),
                  onPressed:
                      _busy ||
                          _draftBusy ||
                          !_attachmentControlsAvailable ||
                          _attempt != null
                      ? null
                      : _voiceMemo,
                ),

              IconButton(
                tooltip: '刷新对话',
                onPressed: () {
                  setState(() => _avatarRefresh++);
                  unawaited(_load());
                },
                icon: const Icon(Icons.refresh),
              ),
              if (V2ProductBuild.liveRtcAvailable)
                IconButton(
                  onPressed: _busy || _draftBusy || !_writeControlsAvailable
                      ? null
                      : () => _call('voice'),
                  tooltip: '语音通话',
                  icon: const Icon(Icons.call_outlined),
                ),
              if (V2ProductBuild.liveRtcAvailable)
                IconButton(
                  onPressed: _busy || _draftBusy || !_writeControlsAvailable
                      ? null
                      : () => _call('video'),
                  tooltip: '视频通话',
                  icon: const Icon(Icons.videocam_outlined),
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (_error != null)
            Padding(padding: const EdgeInsets.all(12), child: Text(_error!)),
          if (_blockNeedsReadback && _session != null)
            TextButton(
              onPressed: _blockBusy
                  ? null
                  : () {
                      final session = _session;
                      if (session != null)
                        _resolveBlock(session, submit: false);
                    },
              child: const Text('核对拉黑结果'),
            ),
          if (!_offline && _sendStatus != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Semantics(liveRegion: true, child: Text(_sendStatus!)),
            ),
          if (_attempt != null &&
              !_offline &&
              !_blockNeedsReadback &&
              _attachmentRejection != null)
            TextButton(
              onPressed: _busy || _draftBusy || !_writeControlsAvailable
                  ? null
                  : _discardRejectedAttachment,
              child: const Text('取消本次附件发送'),
            ),
          if (_attempt != null &&
              !_offline &&
              !_blockNeedsReadback &&
              _attachmentRejection == null)
            TextButton(
              onPressed: _busy || _draftBusy || _retryRead != null
                  ? null
                  : _retryUnconfirmedMessage,
              child: Text(_retryReadFailed ? '重新核对服务器' : '使用原消息编号重试'),
            ),
          if (_writeControlsAvailable && _canSendAttachments == false)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text('当前对话仅支持文字消息。'),
            ),
          if (!_offline && _uploadStatus != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  Text(_uploadStatus!),
                  if (_pendingMedia != null &&
                      !_busy &&
                      !_draftBusy &&
                      _writeControlsAvailable &&
                      _attempt == null)
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () =>
                              _attachment(_pendingMediaKind!, retry: true),
                          child: Text(
                            _readyMediaAsset == null ? '重试上传' : '重试发送附件',
                          ),
                        ),
                        TextButton(
                          onPressed: _removePendingMedia,
                          child: const Text('移除附件'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          if (_historyError != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(_historyError!),
            ),
          Expanded(
            child: ListView(
              key: PageStorageKey<String>(
                'live-chat-history-${_session?.user?.id}-${widget.peerId}',
              ),
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                ..._messages.reversed.map((m) {
                  final senderId = (m['sender_id'] as num?)?.toInt();
                  final sentByMe =
                      senderId != null && senderId == _session?.user?.id;
                  final colors = Theme.of(context).colorScheme;
                  final textColor = sentByMe
                      ? colors.onPrimaryContainer
                      : colors.onSurface;
                  return Align(
                    alignment: sentByMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.84,
                      ),
                      child: Card(
                        key: ValueKey('live-message-${m['id']}'),
                        color: sentByMe
                            ? colors.primaryContainer
                            : colors.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (m['reply'] is Map)
                                Text(
                                  '引用 · ${m['reply']['summary']}',
                                  style: TextStyle(color: textColor),
                                ),
                              Text(
                                m['content']?.toString() ?? '',
                                style: TextStyle(color: textColor),
                              ),
                              for (final a in (m['attachments'] as List? ?? []))
                                if (a['media_asset'] is Map)
                                  if (_images[(a['media_asset']['id'] as num)
                                          .toInt()]
                                      case final bytes?)
                                    InkWell(
                                      key: ValueKey(
                                        'live-chat-image-${a['media_asset']['id']}',
                                      ),
                                      onTap: () => setState(
                                        () => _previewImageId =
                                            (a['media_asset']['id'] as num)
                                                .toInt(),
                                      ),
                                      child: Image.memory(
                                        bytes,
                                        width: 140,
                                        height: 140,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                              for (final a in (m['attachments'] as List? ?? []))
                                if (a['media_asset'] is Map &&
                                    a['media_asset']['media_type'] == 'video')
                                  TextButton.icon(
                                    onPressed: () => _openVideo(
                                      (a['media_asset']['id'] as num).toInt(),
                                    ),
                                    icon: const Icon(Icons.play_circle_outline),
                                    label: const Text('播放私有视频'),
                                  ),
                              for (final a in (m['attachments'] as List? ?? []))
                                if (a['media_asset'] is Map &&
                                    a['media_asset']['media_type'] == 'audio')
                                  if (!V2ProductBuild.nativeVoiceMemoAvailable)
                                    const Text('语音留言 · 本版本暂不可播放')
                                  else
                                    TextButton.icon(
                                      onPressed: _offline
                                          ? null
                                          : () => showDialog<void>(
                                              context: context,
                                              builder: (_) => AlertDialog(
                                                title: const Text('语音留言'),
                                                content: PrivateAudioPlayer(
                                                  assetId:
                                                      (a['media_asset']['id']
                                                              as num)
                                                          .toInt(),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text('关闭'),
                                                  ),
                                                ],
                                              ),
                                            ),
                                      icon: const Icon(Icons.play_arrow),
                                      label: Text(
                                        '播放语音 ${((a['media_asset']['duration_ms'] as num? ?? 0) / 1000).toStringAsFixed(1)}秒',
                                      ),
                                    ),
                              if (!_offline && _attempt == null && !_busy)
                                TextButton(
                                  onPressed: () => setState(() {
                                    _replyId = (m['id'] as num).toInt();
                                    _replyLabel =
                                        m['content']?.toString().isNotEmpty ==
                                            true
                                        ? m['content'].toString()
                                        : '[${m['message_type'] ?? '附件'}]';
                                  }),
                                  child: const Text('引用回复'),
                                ),
                              Text(
                                sentByMe
                                    ? (m['is_read'] == true
                                          ? '我 · 对方已读'
                                          : '我 · 已发送，未读')
                                    : (senderId == widget.peerId ? '对方' : '消息'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: textColor),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (!_offline && _hasOlder)
                  TextButton(
                    key: const ValueKey('load-earlier-messages'),
                    onPressed: _loadingOlder ? null : _loadOlder,
                    child: Text(_loadingOlder ? '正在加载较早消息…' : '加载更早消息'),
                  )
                else if (!_offline && _historyExpanded)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('已显示全部消息'),
                  ),
              ],
            ),
          ),
          if (!_offline && _replyId != null)
            ListTile(
              dense: true,
              title: Text(
                '引用 · ${_replyLabel ?? '原消息'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: _attempt == null
                  ? IconButton(
                      tooltip: '取消引用',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() {
                        _replyId = null;
                        _replyLabel = null;
                      }),
                    )
                  : null,
            ),
          if (!_offline && _draftStatus != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(_draftStatus!),
            ),
          Wrap(
            children: [
              TextButton(
                onPressed:
                    !_draftLoaded ||
                        _draftBusy ||
                        _busy ||
                        _attempt != null ||
                        !_writeControlsAvailable ||
                        _timeLocked
                    ? null
                    : () => _saveDraft(),
                child: Text(_draftBusy ? '正在处理草稿…' : '保存草稿'),
              ),
              TextButton(
                onPressed:
                    !_draftLoaded ||
                        _draftBusy ||
                        _busy ||
                        _attempt != null ||
                        !_writeControlsAvailable ||
                        _timeLocked
                    ? null
                    : () => _saveDraft(clear: true),
                child: const Text('清除草稿'),
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed:
                        _busy ||
                            _draftBusy ||
                            _attempt != null ||
                            _pendingMedia != null ||
                            !_attachmentControlsAvailable ||
                            _timeLocked
                        ? null
                        : _picture,
                    icon: const Icon(Icons.image),
                    tooltip: '发送图片',
                  ),
                  IconButton(
                    onPressed:
                        _busy ||
                            _draftBusy ||
                            _attempt != null ||
                            _pendingMedia != null ||
                            !_attachmentControlsAvailable ||
                            _timeLocked
                        ? null
                        : _video,
                    icon: const Icon(Icons.video_library_outlined),
                    tooltip: '发送短视频',
                  ),
                  Expanded(
                    child: TextField(
                      readOnly:
                          _busy ||
                          _draftBusy ||
                          _attempt != null ||
                          !_writeControlsAvailable ||
                          _timeLocked,
                      key: ValueKey(_offline),
                      controller: _offline ? null : _text,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: '消息内容',
                        hintText: '输入消息',
                        isDense: true,
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        _busy ||
                            _draftBusy ||
                            _attempt != null ||
                            _pendingMedia != null ||
                            !_writeControlsAvailable ||
                            _timeLocked
                        ? null
                        : () => _send(),
                    child: const Text('发送'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
