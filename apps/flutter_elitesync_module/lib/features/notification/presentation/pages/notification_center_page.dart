import 'package:flutter_elitesync_module/app/config/v2_product_build.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_elitesync_module/features/notification/data/datasource/notification_remote_data_source.dart';
import 'notification_preferences_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_elitesync_module/app/router/app_route_names.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/chat_route_state.dart';
import 'package:flutter_elitesync_module/features/buddy_v1013/comment_panel.dart';
import 'package:flutter_elitesync_module/features/platform_v1014/platform_events_page.dart';
import 'package:flutter_elitesync_module/features/platform_v1014/safety_cases_page.dart';
import 'package:flutter_elitesync_module/features/relationships_v1011/relationship_api.dart';
import 'package:flutter_elitesync_module/shared/providers/session_provider.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/providers/chat_providers.dart';
import 'package:flutter_elitesync_module/design_system/components/cards/app_info_section_card.dart';
import 'package:flutter_elitesync_module/design_system/components/feedback/app_feedback.dart';
import 'package:flutter_elitesync_module/design_system/components/layout/browse_scaffold.dart';
import 'package:flutter_elitesync_module/design_system/components/tags/app_choice_chip.dart';
import 'package:flutter_elitesync_module/design_system/theme/app_theme_extensions.dart';
import 'package:flutter_elitesync_module/core/telemetry/frontend_telemetry.dart';
import 'package:flutter_elitesync_module/features/notification/domain/entities/notification_item_entity.dart';
import 'package:flutter_elitesync_module/features/notification/presentation/providers/notification_provider.dart';
import 'package:flutter_elitesync_module/features/notification/presentation/state/notification_privacy_contract.dart';
import 'package:flutter_elitesync_module/shared/presentation_state/app_presentation_state.dart';
import 'package:flutter_elitesync_module/shared/presentation_state/app_presentation_state_view.dart';

class NotificationCenterPage extends ConsumerStatefulWidget {
  const NotificationCenterPage({super.key});

  @override
  ConsumerState<NotificationCenterPage> createState() =>
      _NotificationCenterPageState();
}

class _NotificationCenterPageState extends ConsumerState<NotificationCenterPage>
    with WidgetsBindingObserver {
  List<NotificationItemEntity>? _firstPage;
  List<NotificationItemEntity> _olderItems = [];
  int _historyGeneration = 0;
  int? _nextBeforeId;
  bool _hasOlder = false;
  bool _loadingOlder = false;
  String? _olderError;
  String _channel = 'current';

  FutureProvider<List<NotificationItemEntity>> get _activeList =>
      _channel == 'current'
      ? notificationListProvider
      : notificationChannelProvider(_channel);

  void _resetHistory() {
    _historyGeneration++;
    _firstPage = null;
    _olderItems = [];
    _nextBeforeId = null;
    _hasOlder = false;
    _loadingOlder = false;
    _olderError = null;
  }

  List<NotificationItemEntity> _mergeItems(
    List<NotificationItemEntity> older,
    List<NotificationItemEntity> newer,
  ) {
    final byId = {
      for (final item in [...older, ...newer]) item.id: item,
    };
    return byId.values.toList()..sort((a, b) => b.id.compareTo(a.id));
  }

  void _adoptFirstPage(List<NotificationItemEntity> items) {
    if (identical(items, _firstPage)) return;
    _resetHistory();
    _firstPage = items;
    _nextBeforeId = items is NotificationPage
        ? items.nextBeforeId
        : items.isEmpty
        ? null
        : items.map((item) => item.id).reduce((a, b) => a < b ? a : b);
    _hasOlder =
        (items is NotificationPage ? items.hasMore : items.length >= 50) &&
        (_nextBeforeId ?? 0) > 0;
  }

  Future<void> _loadOlder() async {
    final before = _nextBeforeId;
    if (_loadingOlder || !_hasOlder || before == null || _firstPage == null) {
      return;
    }
    final generation = _historyGeneration;
    final firstPage = _firstPage;
    final channel = _channel;
    final identity = ref.read(sessionProvider).asData?.value.accessToken;
    final epoch = ref.read(relationshipAuthorityEpochProvider);
    bool current() =>
        generation == _historyGeneration &&
        identical(firstPage, _firstPage) &&
        _currentControlledIntent(identity, epoch);
    if (!current()) return;
    setState(() {
      _loadingOlder = true;
      _olderError = null;
    });
    try {
      final source = ref.read(notificationRemoteDataSourceProvider);
      final page = channel == 'current'
          ? await source.fetchOlderNotifications(before)
          : await source.fetchChannel(channel, beforeId: before);
      if (!current()) return;
      final older = page
          .where((item) => item.id > 0 && item.id < before)
          .toList();
      var nextBefore = page.nextBeforeId;
      if (nextBefore == null && older.isNotEmpty) {
        nextBefore = older
            .map((item) => item.id)
            .reduce((a, b) => a < b ? a : b);
      }
      setState(() {
        _olderItems = _mergeItems(_olderItems, older);
        _nextBeforeId = nextBefore;
        _hasOlder =
            page.hasMore &&
            nextBefore != null &&
            nextBefore > 0 &&
            nextBefore < before;
      });
    } catch (_) {
      if (current()) setState(() => _olderError = '较早通知加载失败，已读取的通知仍保留。');
    } finally {
      if (current()) setState(() => _loadingOlder = false);
    }
  }

  List<Widget> _historyControls() => [
    if (_olderError != null)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(_olderError!),
      ),
    if (_hasOlder)
      TextButton(
        key: const ValueKey('notification-load-more'),
        onPressed: _loadingOlder ? null : _loadOlder,
        child: Text(
          _loadingOlder
              ? '正在加载较早通知…'
              : _olderError == null
              ? '加载更早通知'
              : '重试加载更早通知',
        ),
      )
    else if (_olderItems.isNotEmpty)
      const Padding(padding: EdgeInsets.all(8), child: Text('已显示全部通知')),
  ];

  int _intRouteArg(String key, NotificationItemEntity item) {
    final value = item.routeArgs[key];
    if (value is int) return value;
    if (value is num) {
      if (!value.isFinite || value != value.truncateToDouble()) return 0;
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.invalidate(notificationListProvider);
    ref.invalidate(notificationUnreadCountProvider);
    ref
        .read(frontendTelemetryProvider)
        .notificationCenterOpened(sourcePage: 'notification_center');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) _refresh();
  }

  Future<void> _refresh() async {
    setState(_resetHistory);
    final active = _activeList;
    ref.invalidate(active);
    ref.invalidate(notificationUnreadCountProvider);
    try {
      await ref.read(active.future);
    } catch (_) {
      // The provider keeps the failed read visible until the user retries.
    }
  }

  Future<void> _markAllRead() async {
    final identity = ref.read(sessionProvider).asData?.value.accessToken;
    final epoch = ref.read(relationshipAuthorityEpochProvider);
    if (!_currentControlledIntent(identity, epoch)) return;
    final unread = ref.read(notificationUnreadCountProvider).asData?.value;
    try {
      await ref.read(notificationRemoteDataSourceProvider).markAllRead();
    } catch (_) {
      if (_currentControlledIntent(identity, epoch)) {
        await _refresh();
        if (mounted && _currentControlledIntent(identity, epoch)) {
          AppFeedback.showInfo(context, '批量已读结果尚未确认，请核对当前通知');
        }
      }
      return;
    }
    if (!_currentControlledIntent(identity, epoch)) return;
    ref
        .read(frontendTelemetryProvider)
        .notificationAllRead(
          sourcePage: 'notification_center',
          unreadCount: unread,
        );
    ref.invalidate(notificationListProvider);
    ref.invalidate(notificationChannelProvider);
    ref.invalidate(notificationUnreadCountProvider);
    if (!mounted) return;
    AppFeedback.showInfo(context, '已全部标记为已读');
  }

  Future<bool> _markRead(NotificationItemEntity item) async {
    if (item.isRead) return true;
    final identity = ref.read(sessionProvider).asData?.value.accessToken;
    final epoch = ref.read(relationshipAuthorityEpochProvider);
    if (!_currentControlledIntent(identity, epoch)) return false;
    final source = ref.read(notificationRemoteDataSourceProvider);
    try {
      await source.markRead(item.id);
    } catch (_) {
      if (!_currentControlledIntent(identity, epoch)) return false;
      try {
        final latest = await source.fetchNotification(item.id);
        if (!_currentControlledIntent(identity, epoch)) return false;
        if (!latest.isRead) throw StateError('Read status not applied');
      } catch (_) {
        if (mounted && _currentControlledIntent(identity, epoch)) {
          AppFeedback.showInfo(context, '已读结果尚未确认，请刷新通知');
        }
        return false;
      }
    }
    if (!_currentControlledIntent(identity, epoch)) return false;
    ref
        .read(frontendTelemetryProvider)
        .notificationItemOpened(
          sourcePage: 'notification_center',
          kind: item.kind,
        );
    ref.invalidate(notificationListProvider);
    ref.invalidate(notificationChannelProvider);
    ref.invalidate(notificationUnreadCountProvider);
    return true;
  }

  String? _controlledTarget(NotificationItemEntity item) {
    if (NotificationPrivacyContract.isPlatformControlledKind(item.kind)) {
      return NotificationPrivacyContract.platformControlledTarget(item);
    }
    if (item.kind == 'buddy') {
      final id = item.payload['buddy_activity_id'];
      if (id is String &&
          RegExp(
            r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
          ).hasMatch(id)) {
        return id;
      }
    }
    if (item.kind == 'status_comment' || item.kind == 'status_like') {
      final id = int.tryParse(item.payload['status_post_id']?.toString() ?? '');
      if (id != null && id > 0) return '$id';
    }
    return null;
  }

  bool _currentControlledIntent(String? identity, int epoch) {
    if (!mounted) return false;
    final current = ref.read(sessionProvider).asData?.value;
    return mounted &&
        identity != null &&
        current?.isLoggedIn == true &&
        current?.accessToken == identity &&
        ref.read(relationshipAuthorityEpochProvider) == epoch;
  }

  void _discardPlatformAuthority() {
    ref.read(relationshipAuthorityEpochProvider.notifier).invalidate();
    ref.invalidate(notificationListProvider);
    ref.invalidate(notificationUnreadCountProvider);
  }

  Future<bool> _openControlledNotification(
    NotificationItemEntity item,
    String id,
  ) async {
    final session = ref.read(sessionProvider).asData?.value;
    final identity = session?.isLoggedIn == true ? session?.accessToken : null;
    final epoch = ref.read(relationshipAuthorityEpochProvider);
    if (!_currentControlledIntent(identity, epoch)) return false;
    try {
      final path = switch (item.kind) {
        'buddy' => '/buddy/${Uri.encodeComponent(id)}',
        'platform_event' => '/platform-events/${Uri.encodeComponent(id)}',
        'safety_case' => '/safety/own/${Uri.encodeComponent(id)}',
        _ => '/status/posts/$id',
      };
      Map<String, dynamic> result;
      var terminalPlatformResult = false;
      try {
        result = await ref.read(relationshipApiProvider).call('GET', path);
      } on RelationshipFailure catch (failure) {
        if (item.kind != 'platform_event' || failure.statusCode != 404) {
          rethrow;
        }
        if (!_currentControlledIntent(identity, epoch)) return false;
        result = await ref
            .read(relationshipApiProvider)
            .call('GET', '$path/result');
        terminalPlatformResult = true;
      }
      if (!mounted || !_currentControlledIntent(identity, epoch)) return false;
      if (NotificationPrivacyContract.isPlatformControlledKind(item.kind)) {
        final valid = item.kind == 'platform_event'
            ? result['id'] == id &&
                  (terminalPlatformResult
                      ? const [
                              'CANCELLED_BY_USER',
                              'CANCELLED_BY_ORGANIZER',
                              'EXPIRED',
                            ].contains(result['registration_state']) &&
                            result['allowed_actions'] is List &&
                            (result['allowed_actions'] as List).isEmpty
                      : result['title'] is String &&
                            result['marker'] == 'DEV_SYNTHETIC_EVENT' &&
                            const [
                              'OPEN',
                              'CLOSED',
                              'COMPLETED',
                            ].contains(result['state']))
            : result['id'] == id &&
                  const ['reporter', 'subject'].contains(result['role']) &&
                  const [
                    'OPEN',
                    'TRIAGED',
                    'INVESTIGATING',
                    'DISMISSED',
                    'SUBSTANTIATED',
                    'ACTIONED',
                    'CLOSED',
                    'REOPENED_FOR_APPEAL',
                    'CORRECTED',
                  ].contains(result['state']);
        if (!valid) {
          _discardPlatformAuthority();
          AppFeedback.showInfo(context, '当前内容已不可访问，请刷新当前状态');
          return false;
        }
        // Only the current lookup grants navigation. The destination reads its
        // own projection again and never receives this preflight response.
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => item.kind == 'platform_event'
                ? const PlatformEventsPage()
                : const SafetyCasesPage(),
          ),
        );
      } else if (item.kind == 'buddy') {
        final active =
            result['subject'] is String &&
            const [
              'DRAFT',
              'OPEN',
              'REQUESTED',
              'CONFIRMED',
            ].contains(result['state']);
        final terminal =
            const [
              'COMPLETED',
              'CANCELLED',
              'DECLINED',
              'WITHDRAWN',
              'EXPIRED',
            ].contains(result['state']) &&
            result['allowed_actions'] is List &&
            (result['allowed_actions'] as List).isEmpty;
        if (result['id'] != id || (!active && !terminal)) {
          AppFeedback.showInfo(context, '本次活动已不可访问，请刷新当前状态');
          return false;
        }
        context.push('/buddy-v1013');
      } else {
        final post = result['item'];
        if (post is! Map ||
            post['id'].toString() != id ||
            post['body'] is! String) {
          AppFeedback.showInfo(context, '当前动态已不可访问，请刷新当前状态');
          return false;
        }
        if (item.kind == 'status_like') {
          context.push('${AppRouteNames.statusDetail}/$id');
          return true;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('作品评论')),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CommentPanel(postId: int.parse(id)),
              ),
            ),
          ),
        );
      }
      return true;
    } catch (_) {
      if (mounted && _currentControlledIntent(identity, epoch)) {
        if (NotificationPrivacyContract.isPlatformControlledKind(item.kind)) {
          _discardPlatformAuthority();
        }
        AppFeedback.showInfo(context, '当前访问未完成，请检查网络或权限后重试');
      }
      return false;
    }
  }

  bool _isUnavailableRtc(NotificationItemEntity item) =>
      !V2ProductBuild.liveRtcAvailable &&
      (item.kind.startsWith('rtc_call_') ||
          const {'rtc_call', 'rtc_call_result', 'rtc_incoming_call'}
              .contains(item.routeName.trim()));

  Future<bool> _openNotification(NotificationItemEntity item) async {
    if (_isUnavailableRtc(item)) return false;
    if (item.isHistorical) {
      _refresh();
      AppFeedback.showInfo(context, '这条通知已失效');
      return false;
    }
    final controlledTarget = _controlledTarget(item);
    if (controlledTarget != null) {
      return _openControlledNotification(item, controlledTarget);
    }
    if (NotificationPrivacyContract.isPlatformControlledKind(item.kind)) {
      _discardPlatformAuthority();
      AppFeedback.showInfo(context, '当前通知目标不可用，请刷新当前状态');
      return false;
    }
    final routeName = item.routeName.trim();
    if (routeName.isEmpty) {
      AppFeedback.showInfo(context, '这条通知没有可打开页面，可先标记已读');
      return false;
    }
    if (routeName == 'chat_room') {
      final conversationId = _intRouteArg('conversation_id', item);
      if (conversationId <= 0) {
        AppFeedback.showInfo(context, '聊天目标缺失，暂无法打开');
        return false;
      }
      try {
        final identity = ref.read(sessionProvider).asData?.value.accessToken;
        final epoch = ref.read(relationshipAuthorityEpochProvider);
        ref.invalidate(conversationDetailProvider(conversationId));
        final conversation = await ref.read(
          conversationDetailProvider(conversationId).future,
        );
        if (!_currentControlledIntent(identity, epoch)) return false;
        final peerUserId = conversation.peerUserId;
        final resolvedConversationId = conversation.conversationId;
        if (!mounted ||
            conversation.entryKind != 'stored_conversation' ||
            resolvedConversationId == null ||
            resolvedConversationId <= 0 ||
            resolvedConversationId != conversationId ||
            peerUserId == null ||
            peerUserId <= 0) {
          if (mounted) {
            AppFeedback.showInfo(context, '暂时无法打开这段会话，请稍后重试');
          }
          return false;
        }
        if (ref.read(appEnvProvider).restorationLocalBuild) {
          context.push('/live-chat/$peerUserId');
          return true;
        }
        final routeState = ChatRouteState.stored(
          conversationId: resolvedConversationId,
          peerUserId: peerUserId,
          matchId: conversation.matchId,
          title: conversation.name,
        );
        context.push(
          '${AppRouteNames.chatRoom}/${routeState.canonicalSegment}',
          extra: routeState,
        );
        return true;
      } catch (_) {
        if (mounted) {
          AppFeedback.showInfo(context, '暂时无法打开这段会话，请稍后重试');
        }
        return false;
      }
    }
    if (routeName == 'status_author') {
      AppFeedback.showInfo(context, '当前访问权限尚未建立，暂无法打开');
      return false;
    }
    if (routeName == 'match_detail' ||
        routeName == 'match_result' ||
        routeName == 'match_intention') {
      context.go(AppRouteNames.progressMatch);
      return true;
    }
    if (routeName == 'questionnaire_history') {
      context.go(AppRouteNames.questionnaireHistory);
      return true;
    }
    if (routeName == 'journey_task') {
      final proposalId = item.routeArgs['proposal_id'];
      if (item.todoKind == 'proposal_response') {
        if (proposalId is! String ||
            !RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(proposalId)) {
          return false;
        }
        _openTaskPage(Uri(path: AppRouteNames.progressMatch,
          queryParameters: {'proposalId': proposalId}).toString());
      } else {
        _openTaskPage(AppRouteNames.progressMatch);
      }
      return true;
    }
    if (routeName == 'content_detail') {
      final contentId = (item.routeArgs['content_id'] ?? '').toString();
      if (contentId.isNotEmpty) {
        context.push('${AppRouteNames.contentDetail}/$contentId');
        return true;
      }
      AppFeedback.showInfo(context, '内容目标缺失，暂无法打开');
      return false;
    }
    if (routeName == 'connection_current') {
      final peer = _intRouteArg('peer_id', item);
      if (peer <= 0) return false;
      _openTaskPage('/live-connection?peerId=$peer');
      return true;
    }
    if (routeName == 'showcase_current') {
      context.push(AppRouteNames.personalShowcase);
      return true;
    }
    if (routeName == 'rtc_call_result') {
      final callId = _intRouteArg('call_id', item);
      if (callId <= 0) return false;
      context.push('${AppRouteNames.rtcCallResult}/$callId');
      return true;
    }
    if (routeName == 'rtc_call') {
      final callId = _intRouteArg('call_id', item);
      final title = (item.routeArgs['title'] ?? item.title).toString();
      if (callId > 0) {
        switch (item.kind) {
          case 'rtc_call_invite':
            context.push(
              '${AppRouteNames.rtcIncomingCall}/$callId',
              extra: title,
            );
            return true;
          case 'rtc_call_rejected':
          case 'rtc_call_missed':
          case 'rtc_call_ended':
            context.push(
              '${AppRouteNames.rtcCallResult}/$callId',
              extra: title,
            );
            return true;
          default:
            context.push('${AppRouteNames.rtcCall}/$callId', extra: title);
            return true;
        }
      }
      AppFeedback.showInfo(context, '通话目标缺失，暂无法打开');
      return false;
    }
    if (routeName == 'settings') {
      context.go(AppRouteNames.settings);
      return true;
    }
    if (routeName == 'social_baseline') {
      _openTaskPage(AppRouteNames.socialBaseline);
      return true;
    }
    AppFeedback.showInfo(context, '暂无法打开该通知');
    return false;
  }

  Future<void> _openTaskPage(String path) async {
    final identity = ref.read(sessionProvider).asData?.value.accessToken;
    await context.push(path);
    if (mounted &&
        identity == ref.read(sessionProvider).asData?.value.accessToken) {
      await _refresh();
    }
  }

  Future<void> _openAndMarkRead(NotificationItemEntity item) async {
    final identity = ref.read(sessionProvider).asData?.value.accessToken;
    final intentEpoch = ref.read(relationshipAuthorityEpochProvider);
    if (!_currentControlledIntent(identity, intentEpoch)) return;
    try {
      item = await ref
          .read(notificationRemoteDataSourceProvider)
          .fetchNotification(item.id);
    } catch (_) {
      if (mounted && _currentControlledIntent(identity, intentEpoch)) {
        AppFeedback.showInfo(context, '当前通知已不可访问，请刷新后重试');
      }
      return;
    }
    if (!_currentControlledIntent(identity, intentEpoch)) return;
    final opened = await _openNotification(item);
    if (!opened || !mounted) return;
    if (!_currentControlledIntent(identity, intentEpoch)) return;
    await _markRead(item);
  }

  Future<void> _markReadOnly(NotificationItemEntity item) async {
    final marked = await _markRead(item);
    if (!marked || !mounted) return;
    AppFeedback.showInfo(context, '已标记为已读');
  }

  Future<void> _handlePrimaryAction(NotificationItemEntity item) async {
    if (_isUnavailableRtc(item) ||
        (item.routeName.trim().isEmpty &&
            _controlledTarget(item) == null &&
            !NotificationPrivacyContract.isPlatformControlledKind(item.kind))) {
      await _markReadOnly(item);
      return;
    }
    await _openAndMarkRead(item);
  }

  String _formatTime(String raw) {
    if (raw.isEmpty) return '刚刚';
    final time = DateTime.tryParse(raw);
    if (time == null) return raw;
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes} 分钟前';
    if (diff.inDays < 1) return '${diff.inHours} 小时前';
    return '${time.month}-${time.day}';
  }

  Widget _buildNotificationCard(NotificationItemEntity item, dynamic t) {
    if (item.isHistorical) {
      return ListTile(
        key: ValueKey('notification-card-${item.id}'),
        title: const Text('通知已不可用'),
      );
    }
    if (_isUnavailableRtc(item)) {
      return ListTile(
        key: ValueKey('notification-card-${item.id}'),
        title: const Text('通话通知'),
        subtitle: const Text('本版本暂不提供实时语音和视频通话。'),
        trailing: item.isRead
            ? null
            : OutlinedButton(
                onPressed: () => _markReadOnly(item),
                child: const Text('标记已读'),
              ),
      );
    }
    final privacyPresentation = NotificationPrivacyContract.inAppPreviewFor(
      item,
    );
    return Container(
      key: ValueKey('notification-card-${item.id}'),
      decoration: BoxDecoration(
        color: t.browseSurface,
        borderRadius: BorderRadius.circular(t.radius.lg),
        border: Border.all(
          color: item.isRead
              ? t.browseBorder
              : t.brandPrimary.withValues(alpha: 0.18),
        ),
      ),
      padding: EdgeInsets.all(t.spacing.cardPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: item.isRead
                  ? t.textSecondary.withValues(alpha: 0.12)
                  : t.brandPrimary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(t.radius.md),
            ),
            child: Icon(
              Icons.notifications_outlined,
              size: 18,
              color: item.isRead ? t.textSecondary : t.brandPrimary,
            ),
          ),
          SizedBox(width: t.spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        privacyPresentation.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: t.textPrimary,
                          fontWeight: item.isRead
                              ? FontWeight.w600
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!item.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        margin: EdgeInsets.only(
                          top: t.spacing.xxs,
                          left: t.spacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: t.brandPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                if (privacyPresentation.body.isNotEmpty) ...[
                  SizedBox(height: t.spacing.xxs),
                  Text(
                    privacyPresentation.body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: t.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
                SizedBox(height: t.spacing.xs),
                Wrap(
                  spacing: t.spacing.xs,
                  children: [
                    AppChoiceChip(
                      label: privacyPresentation.categoryLabel,
                      selected: !item.isRead,
                      onTap: null,
                    ),
                    Text(
                      _formatTime(item.createdAt),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
                if (item.todoDueAt case final deadline?)
                  Text('待处理 · 截止 ${_formatDeadline(deadline)}')
                else if (item.todoKind != null)
                  const Text('待处理'),
                SizedBox(height: t.spacing.xs),
                Wrap(
                  spacing: t.spacing.xs,
                  runSpacing: t.spacing.xs,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _handlePrimaryAction(item),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: Text(
                        item.routeName.trim().isEmpty &&
                                _controlledTarget(item) == null &&
                                !NotificationPrivacyContract.isPlatformControlledKind(
                                  item.kind,
                                )
                            ? '仅标记已读'
                            : privacyPresentation.actionLabel,
                      ),
                    ),
                    if (!item.isRead)
                      OutlinedButton.icon(
                        onPressed: () => _markReadOnly(item),
                        icon: const Icon(Icons.done_rounded),
                        label: const Text('标记已读'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeList;
    ref.listen(active, (previous, next) {
      if (next.isLoading || next.hasError) setState(_resetHistory);
    });
    ref.listen(sessionProvider, (previous, next) {
      if (previous?.asData?.value.accessToken !=
              next.asData?.value.accessToken ||
          previous?.asData?.value.isLoggedIn != next.asData?.value.isLoggedIn) {
        setState(_resetHistory);
      }
    });
    ref.listen(
      relationshipAuthorityEpochProvider,
      (_, next) => setState(_resetHistory),
    );
    final listAsync = ref.watch(active);
    final unreadAsync = ref.watch(notificationUnreadCountProvider);
    final t = context.appTokens;

    return Scaffold(
      backgroundColor: t.browseBackground,
      body: BrowseScaffold(
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '通知中心',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: t.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '刷新通知',
                  onPressed: _refresh,
                  icon: Icon(Icons.refresh_rounded, color: t.textSecondary),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final (value, label) in [
                  ('current', '通知'),
                  ('todo', '待办'),
                  ('history', '历史'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _channel == value,
                    onSelected: (selected) {
                      if (!selected) return;
                      setState(() {
                        _channel = value;
                        _resetHistory();
                      });
                    },
                  ),
              ],
            ),
            IconButton(
              tooltip: '通知设置',
              icon: const Icon(Icons.tune),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationPreferencesPage(),
                ),
              ),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: listAsync.when(
            skipLoadingOnReload: false,
            skipLoadingOnRefresh: false,
            loading: () => const AppPresentationStateView(
              state: AppPresentationState.loading(
                safeTitle: '正在读取通知',
                safeBody: '请稍候',
              ),
              loadingLines: 6,
            ),
            error: (e, _) => ListView(
              padding: EdgeInsets.only(bottom: t.spacing.huge),
              children: [
                AppPresentationStateView(
                  state: const AppPresentationState.retryableError(
                    safeTitle: '通知加载失败',
                    safeBody: '暂时无法加载通知，请稍后重试',
                    safeActionLabel: '重新加载',
                  ),
                  onRetryRead: _refresh,
                ),
              ],
            ),
            data: (firstPage) {
              _adoptFirstPage(firstPage);
              final items = _mergeItems(_olderItems, firstPage);
              final unread =
                  (unreadAsync.isLoading ? null : unreadAsync.asData?.value) ??
                  items.where((e) => !e.isRead).length;
              if (items.isEmpty) {
                final emptyState = _hasOlder
                    ? const AppPresentationState.empty(
                        safeTitle: '本页暂无可显示提醒',
                        safeBody: '可以继续查看更早的提醒',
                      )
                    : const AppPresentationState.empty(
                        safeTitle: '当前没有提醒',
                        safeBody: '新的匹配、消息和资料提醒会显示在这里',
                      );
                return ListView(
                  key: ValueKey('notification-list-$_historyGeneration'),
                  padding: EdgeInsets.only(bottom: t.spacing.huge),
                  children: [
                    AppInfoSectionCard(
                      title: '站内提醒',
                      subtitle: '匹配、消息与资料提醒',
                      leadingIcon: Icons.notifications_active_outlined,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${emptyState.safeTitle}。${emptyState.safeBody}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: t.textSecondary),
                            ),
                          ),
                          AppChoiceChip(
                            label: '去首页',
                            leading: const Icon(Icons.home_outlined),
                            onTap: () => context.go(AppRouteNames.home),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: t.spacing.sm),
                    ..._historyControls(),
                  ],
                );
              }

              return ListView(
                key: ValueKey('notification-list-$_historyGeneration'),
                padding: EdgeInsets.only(bottom: t.spacing.huge),
                children: [
                  if (_channel == 'current')
                    AppInfoSectionCard(
                      title: '站内提醒',
                      subtitle: '匹配、消息与资料提醒',
                      leadingIcon: Icons.notifications_active_outlined,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _unreadSummaryText(unread),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: t.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          AppChoiceChip(
                            label: '全部已读',
                            leading: const Icon(Icons.done_all_rounded),
                            onTap: _markAllRead,
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: t.spacing.sm),
                  SizedBox(height: t.spacing.md),
                  ...items.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: t.spacing.sm),
                      child: _buildNotificationCard(item, t),
                    ),
                  ),
                  ..._historyControls(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

String _unreadSummaryText(int unread) {
  if (unread > 20) return '有未读提醒';
  return '未读 $unread 条';
}

String _formatDeadline(DateTime deadline) {
  final local = deadline.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)} '
      '${two(local.hour)}:${two(local.minute)}（本机时区）';
}
