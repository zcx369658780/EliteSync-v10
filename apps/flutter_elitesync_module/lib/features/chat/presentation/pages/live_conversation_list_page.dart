import 'package:flutter_elitesync_module/app/config/v2_product_build.dart';
import 'package:flutter_elitesync_module/design_system/components/layout/ui_s3_canvas.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_elitesync_module/core/network/network_result.dart';
import 'package:flutter_elitesync_module/core/network/transport_error.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';
import 'package:flutter_elitesync_module/shared/providers/session_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_elitesync_module/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_elitesync_module/features/relationships_v1011/relationship_api.dart';
import 'package:flutter_elitesync_module/core/storage/private_cache_service.dart';

class LiveConversationListPage extends ConsumerStatefulWidget {
  const LiveConversationListPage({super.key});
  @override
  ConsumerState<LiveConversationListPage> createState() =>
      _LiveConversationListPageState();
}

class _LiveConversationListPageState
    extends ConsumerState<LiveConversationListPage>
    with WidgetsBindingObserver {
  SessionState? _session;
  List<Map<String, dynamic>> _items = [];
  bool _busy = false;
  String? _error;
  int _epoch = 0;
  bool _hiddenOnly = false;
  bool _offlineReadOnly = false;
  bool _trustedContextLocked = false;
  bool _foreground = true;
  String? _cacheStatus;
  PrivateCachePurgeStatus? _cleanupStatus;
  Timer? _retentionTimer;
  Timer? _refreshTimer;
  PrivateCacheService get _cache =>
      PrivateCacheService.forStorage(ref.read(secureStorageProvider));
  String get _cacheObject =>
      'live-conversations:${_hiddenOnly ? 'hidden' : 'visible'}';
  late final ProviderSubscription<int> _authoritySubscription;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _retentionTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => unawaited(_checkRetention()),
    );
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_refresh(automatic: true)),
    );
    _authoritySubscription = ref.listenManual(
      relationshipAuthorityEpochProvider,
      (_, next) {
        _cache.beginOnlineRevalidation();
        setState(() {
          _epoch++;
          _busy = false;
          _items = [];
          _error = null;
          _offlineReadOnly = false;
          _cacheStatus = null;
        });
        Future.microtask(_refresh);
      },
    );
    Future.microtask(_refresh);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _retentionTimer?.cancel();
    _refreshTimer?.cancel();
    _authoritySubscription.close();
    _epoch++;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_foreground) {
        unawaited(_checkRetention());
        return;
      }
      // The list still needs its own current read. A retained chat can use
      // only its separately scoped receipt after a transport failure.
      _cache.beginForegroundRevalidation();
      setState(() => _foreground = true);
      // Wait for other retained routes to finish invalidating shared grants.
      scheduleMicrotask(_refresh);
    } else {
      setState(() {
        _epoch++;
        _busy = false;
        _foreground = false;
        _items = [];
        _offlineReadOnly = false;
        if (!_trustedContextLocked) _cacheStatus = null;
        _error = null;
      });
    }
  }

  void _lockDisplay(String message, {PrivateCachePurgeStatus? purgeStatus}) {
    // A queued poll may see only "untrusted" after another retention check
    // completed/failed the purge. Keep that first concrete cleanup receipt.
    if (_trustedContextLocked && _cleanupStatus != null && !_cache.isUnlocked) {
      return;
    }
    _cleanupStatus = switch (purgeStatus) {
      PrivateCachePurgeStatus.completed ||
      PrivateCachePurgeStatus.failed => purgeStatus,
      _ => null,
    };
    _items = [];
    _offlineReadOnly = false;
    _trustedContextLocked = true;
    _cacheStatus = message;
    _error = null;
  }

  Future<void> _checkRetention() async {
    if (!_foreground) return;
    final session = _session;
    final epoch = _epoch;
    if (session == null || session.onlineOnly) return;
    final purge = await _cache.purgeExpired();
    if (!_current(session, epoch)) return;
    if (!_cache.isUnlocked ||
        purge.status == PrivateCachePurgeStatus.completed ||
        purge.status == PrivateCachePurgeStatus.failed) {
      setState(
        () => _lockDisplay(_purgeMessage(purge), purgeStatus: purge.status),
      );
      return;
    }
    if (_busy) return;
    final offline = _cache.isOffline;
    final saved = offline
        ? await _cache.readOffline(_cacheObject)
        : await _cache.readOnlineAuthorized(_cacheObject);
    if (!_current(session, epoch) || _busy || offline != _cache.isOffline) {
      return;
    }
    if (saved == null) {
      setState(() => _lockDisplay('当前私有内容的读取资格已失效，请重新核验或在线登录。'));
    }
  }

  String _purgeMessage(PrivateCachePurgeReceipt receipt) =>
      switch (receipt.status) {
        PrivateCachePurgeStatus.completed => '私有缓存已到期并完成清理，请重新在线登录。',
        PrivateCachePurgeStatus.failed => '私有缓存清理失败，内容已锁定，请重新在线登录后重试清理。',
        _ => '无法确认可信登录与设备时间，私有内容已锁定，请重新在线登录。',
      };

  Map<String, dynamic> _savedItem(Map<String, dynamic> item) => {
    'peer_user_id': item['peer_user_id'],
    'conversation_id': _conversationId(item),
    'room_key': item['room_key'],
    'name': (item['name'] ?? '会话对象').toString(),
    'unread': 0,
  };

  Future<void> _showOwnedOfflineCopy(
    SessionState session,
    int epoch,
    int revalidation,
  ) async {
    _cache.enterOffline(cachedObject: _cacheObject);
    final purge = await _cache.purgeExpired();
    final saved = await _cache.readOffline(_cacheObject);
    if (!_current(session, epoch) ||
        revalidation != _cache.onlineRevalidationEpoch) {
      return;
    }
    if (!_cache.isUnlocked ||
        purge.status == PrivateCachePurgeStatus.completed ||
        purge.status == PrivateCachePurgeStatus.failed) {
      _lockDisplay(_purgeMessage(purge), purgeStatus: purge.status);
      return;
    }
    if (saved == null || saved['items'] is! List) {
      _items = [];
      _error = '当前离线，没有本次可信登录并经服务端核验后保存的加密会话。';
      return;
    }
    final decoded = <Map<String, dynamic>>[];
    for (final raw in saved['items'] as List) {
      if (raw is! Map ||
          raw['peer_user_id'] is! int ||
          (raw['peer_user_id'] as int) <= 0) {
        _cache.lock();
        _lockDisplay('私有缓存校验失败，内容已锁定，请重新在线登录。');
        return;
      }
      decoded.add(_savedItem(Map<String, dynamic>.from(raw)));
    }
    _items = decoded;
    _trustedContextLocked = false;
    _offlineReadOnly = true;
    _error = null;
    _cacheStatus = '离线只读：仅显示本次在线核验后加密保存的内容；不能实时得知远端撤权，联网后须先重新核验。';
  }

  Future<void> _visibility(Map<String, dynamic> item) async {
    if (_offlineReadOnly || _trustedContextLocked || !_foreground) return;
    final session = _session;
    final epoch = _epoch;
    if (session == null || !_current(session, epoch)) return;
    final id = _conversationId(item);
    if (id == null) {
      setState(() => _error = '服务端未提供会话身份，未执行隐藏。');
      return;
    }
    try {
      await ref.read(relationshipApiProvider).call(
        'POST',
        '/conversations/$id/visibility',
        {'hidden': !_hiddenOnly},
      );
      if (!_current(session, epoch)) return;
      ref.read(relationshipAuthorityEpochProvider.notifier).invalidate();
    } catch (e) {
      if (_current(session, epoch)) setState(() => _error = '$e');
    }
  }

  int? _conversationId(Map<String, dynamic> item) {
    final id = int.tryParse('${item['conversation_id']}');
    return id != null && id > 0 ? id : null;
  }

  bool _current(SessionState session, int epoch) =>
      mounted &&
      epoch == _epoch &&
      identical(ref.read(sessionProvider).asData?.value, session);
  Future<void> _refresh({bool automatic = false}) async {
    if (!mounted ||
        _busy ||
        !_foreground ||
        (automatic && _trustedContextLocked)) {
      return;
    }
    final epoch = _epoch;
    final cache = _cache;
    final route = ModalRoute.of(context);
    var revalidation = cache.onlineRevalidationEpoch;
    bool current(SessionState session) =>
        _current(session, epoch) &&
        revalidation == cache.onlineRevalidationEpoch;
    setState(() {
      _busy = true;
      _error = null;
      if (!automatic) {
        _items = [];
        _offlineReadOnly = false;
      }
    });
    SessionState? started;
    try {
      final session = await ref.read(sessionProvider.future);
      started = session;
      if (!current(session)) return;
      if (!session.isLoggedIn) throw StateError('请登录后读取会话。');
      _session = session;
      if (!session.onlineOnly) {
        if (_trustedContextLocked && !_cache.isUnlocked) return;
        final purge = await _cache.purgeExpired();
        if (!current(session)) return;
        if (purge.status == PrivateCachePurgeStatus.completed ||
            purge.status == PrivateCachePurgeStatus.failed) {
          _lockDisplay(_purgeMessage(purge), purgeStatus: purge.status);
          return;
        }
      }
      final startedOffline = cache.isOffline;
      final response = await ref
          .read(apiClientProvider)
          .get(
            '/api/v1/conversations',
            query: {'hidden_only': _hiddenOnly ? 1 : 0},
            options: Options(
              extra: {requestSessionGuardKey: () => current(session)},
            ),
          );
      if (!current(session)) return;
      final hasServerResponse =
          response is NetworkSuccess<Map<String, dynamic>> ||
          (response is NetworkFailure<Map<String, dynamic>> &&
              response.statusCode != null);
      final authorityRejected =
          response is NetworkFailure<Map<String, dynamic>> &&
          const {401, 403}.contains(response.statusCode);
      if (hasServerResponse &&
          (!cache.isOffline || startedOffline || authorityRejected)) {
        cache.observeForegroundServerResponse();
        if (cache.isOffline) {
          cache.beginOnlineRevalidation(recoveredFromRetainedList: true);
          revalidation = cache.onlineRevalidationEpoch;
        }
      }
      if (response is NetworkFailure<Map<String, dynamic>>) {
        if (response.statusCode == null &&
            isTransportUnavailable(response.error)) {
          if (session.onlineOnly) {
            _items = [];
            _offlineReadOnly = false;
            _cacheStatus = null;
            _error = '网络连接中断，联网后可重新读取会话。';
            return;
          }
          if (route?.isCurrent == false && !cache.isOffline) {
            // A covered list must not switch the shared cache offline while
            // the active chat is saving a separately verified text receipt.
            _items = [];
            _offlineReadOnly = false;
            _cacheStatus = null;
            _error = '暂时无法更新会话，请稍后重试。';
            return;
          }
          await _showOwnedOfflineCopy(session, epoch, revalidation);
          return;
        }
        if (automatic &&
            (response.statusCode == 408 ||
                response.statusCode == 429 ||
                (response.statusCode ?? 0) >= 500)) {
          if (session.onlineOnly) {
            _items = [];
            _cacheStatus = null;
            _error = '暂时无法更新会话，请稍后重试。';
          } else if (!_cache.isUnlocked) {
            _lockDisplay('无法确认可信登录与设备时间，私有内容已锁定，请重新在线登录。');
          } else {
            _error = '暂时无法更新会话，请稍后重试。';
          }
          return;
        }
        _cache.revokeObject(_cacheObject);
        if (response.statusCode == 404) {
          _items = [];
          _offlineReadOnly = false;
          _cacheStatus = null;
          _error = '当前没有可读取的会话。请先完成双方连接和消息同意，或刷新核验。';
          return;
        }
        throw StateError(
          '${response.message}（HTTP ${response.statusCode ?? "未知"}）',
        );
      }
      final data = (response as NetworkSuccess<Map<String, dynamic>>).data;
      if (data['ok'] != true || data['items'] is! List) {
        throw StateError('会话响应未确认。');
      }
      final items = <Map<String, dynamic>>[];
      final rooms = <int, String>{};
      for (final raw in data['items'] as List) {
        if (raw is! Map ||
            raw['peer_user_id'] is! int ||
            (raw['peer_user_id'] as int) <= 0) {
          throw StateError('会话对象身份无效。');
        }
        items.add(Map<String, dynamic>.from(raw));
        final room = raw['room_key'];
        if (room is String && room.isNotEmpty) {
          rooms[raw['peer_user_id'] as int] = room;
        }
      }
      // An ordinary current list read authorizes this object, not a global
      // reset that can invalidate a retained foreground chat's in-flight save.
      // Actual offline recovery must still discard all old read grants.
      final changedRoom = cache.observeRetainedListRooms(rooms);
      if (!current(session)) return;
      if (session.onlineOnly) {
        _items = items;
        _offlineReadOnly = false;
        _cacheStatus = null;
        return;
      }
      if (cache.isOffline) {
        // A pre-loss list success can retire a changed generation. It cannot
        // otherwise prove that the foreground conversation is back online.
        if (!changedRoom || cache.hasOfflineChatTextGrants) return;
        cache.beginOnlineRevalidation(recoveredFromRetainedList: true);
        revalidation = cache.onlineRevalidationEpoch;
      }
      if (_offlineReadOnly) {
        setState(() {
          _items = [];
          _cacheStatus = null;
        });
      }
      final saved = await _cache.saveAuthorized(
        _cacheObject,
        {'items': items.map(_savedItem).toList()},
        expectedAccountId: session.user?.id,
        isCurrent: () => current(session),
      );
      if (!current(session)) return;
      if (!saved || !_cache.isUnlocked) {
        _lockDisplay('加密私有缓存未能确认保存或可信登录已失效，内容已锁定，请重新在线登录。');
        return;
      }
      _trustedContextLocked = false;
      _cleanupStatus = null;
      _offlineReadOnly = false;
      _cacheStatus = '会话已加密保存在本机';
      _items = items;
    } catch (error) {
      if (mounted && epoch == _epoch && (started == null || current(started))) {
        _items = [];
        _error = '会话读取未确认：$error';
      }
    } finally {
      if (mounted && epoch == _epoch) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionProvider, (previous, next) {
      if (_session != null && !identical(_session, next.asData?.value)) {
        final current = next.asData?.value;
        if (current?.isLoggedIn != true ||
            _cache.accountId != current?.user?.id) {
          _cache.lock();
        }
        setState(() {
          _epoch++;
          _session = null;
          _items = [];
          _error = null;
          _busy = false;
          _offlineReadOnly = false;
          _trustedContextLocked = false;
          _cleanupStatus = null;
          _cacheStatus = null;
        });
        if (current?.isLoggedIn == true) Future.microtask(_refresh);
      }
    });
    final session = ref.watch(sessionProvider).asData?.value;
    final items =
        _foreground &&
            !_trustedContextLocked &&
            session?.isLoggedIn == true &&
            identical(session, _session)
        ? _items
        : <Map<String, dynamic>>[];
    final showEmpty =
        _foreground &&
        session?.isLoggedIn == true &&
        identical(session, _session) &&
        !_busy &&
        _error == null &&
        !_trustedContextLocked &&
        items.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('消息'),
        actions: [
          if (V2ProductBuild.integratedNavigation)
            IconButton(
              tooltip: '站内通知',
              onPressed: () => context.push('/notifications'),
              icon: const Icon(Icons.notifications_none_outlined),
            ),
          IconButton(
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新会话',
          ),
        ],
      ),
      body: uiS3Background(
        ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
          itemCount: items.length + 1,
          findChildIndexCallback: (key) {
            if (key is! ValueKey<int>) return null;
            final index = items.indexWhere(
              (row) => row['peer_user_id'] == key.value,
            );
            return index < 0 ? null : index + 1;
          },
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_cacheStatus != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _cacheStatus!,
                        key: const ValueKey('live-private-cache-status'),
                      ),
                    ),
                  if (!_foreground) const Text('正在更新会话'),
                  if (_offlineReadOnly) const Text('离线浏览，联网后可继续聊天'),
                  Card(
                    child: SwitchListTile(
                      title: const Text('查看我隐藏的会话'),
                      subtitle: const Text('可随时找回，消息会保留'),
                      value: _hiddenOnly,
                      onChanged:
                          _busy || _offlineReadOnly || _trustedContextLocked
                          ? null
                          : (value) {
                              setState(() {
                                _hiddenOnly = value;
                                _items = [];
                              });
                              _refresh();
                            },
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_busy && items.isEmpty) const LinearProgressIndicator(),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (showEmpty)
                    ListTile(
                      title: Text(_hiddenOnly ? '没有隐藏的会话' : '暂无会话'),
                      subtitle: _hiddenOnly
                          ? null
                          : const Text('双方都同意聊天后，可从关系进度进入会话。'),
                    ),
                ],
              );
            }
            final item = items[index - 1];
            final time = item['last_time']?.toString().trim();
            return Card(
              key: ValueKey(item['peer_user_id'] as int),
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onPrimaryContainer,
                  child: const Icon(Icons.person_outline),
                ),
                title: Text(
                  (item['name'] ?? '会话对象 ${item['peer_user_id']}').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  (item['last_message'] ?? '').toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (time != null && time.isNotEmpty)
                          Text(
                            time,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        Text('未读 ${(item['unread'] as num?)?.toInt() ?? 0}'),
                      ],
                    ),
                    if (!_offlineReadOnly && _conversationId(item) != null)
                      PopupMenuButton<String>(
                        tooltip: '会话选项',
                        onSelected: (_) => _visibility(item),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'visibility',
                            child: Text(_hiddenOnly ? '找回会话入口' : '仅对我隐藏'),
                          ),
                        ],
                      ),
                  ],
                ),
                onLongPress: _offlineReadOnly || _conversationId(item) == null
                    ? null
                    : () => _visibility(item),
                onTap: _hiddenOnly || _offlineReadOnly
                    ? null
                    : () => context.push('/live-chat/${item['peer_user_id']}'),
              ),
            );
          },
        ),
        kind: UiS3Backdrop.quiet,
        showEmptyArt: showEmpty && !_hiddenOnly,
      ),
    );
  }
}
