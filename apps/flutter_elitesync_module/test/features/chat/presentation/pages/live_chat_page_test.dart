import 'package:flutter_elitesync_module/design_system/theme/app_theme.dart';
import 'package:flutter_elitesync_module/app/config/app_env.dart';
import 'package:flutter_elitesync_module/app/config/app_flavor.dart';
import 'package:flutter_elitesync_module/features/profile/avatar/avatar_api.dart';
import 'package:flutter_elitesync_module/features/profile/avatar/authenticated_avatar.dart';
import '../../../../support/synthetic_private_login.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_elitesync_module/core/network/api_client.dart';
import 'package:flutter_elitesync_module/core/storage/private_cache_service.dart';
import 'package:flutter_elitesync_module/core/network/network_result.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';
import 'package:flutter_elitesync_module/shared/providers/session_provider.dart';
import 'package:flutter_elitesync_module/shared/models/user_summary.dart';
import 'package:flutter_elitesync_module/shared/enums/auth_status.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/pages/live_chat_page.dart';
import 'package:flutter_elitesync_module/features/relationships_v1011/relationship_api.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/voice_memo_panel.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/private_audio_player.dart';
import 'package:flutter_elitesync_module/features/chat/data/gateway/chat_media_gateway.dart';
import 'package:flutter_elitesync_module/core/network/interceptors/auth_interceptor.dart';

class _Session extends SessionNotifier {
  void relogin() => state = AsyncData(
    SessionState(
      status: AuthStatus.authenticated,
      user: const UserSummary(id: 1, phone: 'fictional'),
    ),
  );
  @override
  SessionState build() => const SessionState(
    status: AuthStatus.authenticated,
    user: UserSummary(id: 1, phone: 'fictional'),
  );
}

class _AvatarSession extends _Session {
  @override
  SessionState build() => const SessionState(
    status: AuthStatus.authenticated,
    accessToken: 'fictional-avatar-session',
    user: UserSummary(id: 1, phone: 'fictional'),
  );
}

class _OnlineOnlySession extends _Session {
  @override
  SessionState build() => const SessionState(
    status: AuthStatus.authenticated,
    user: UserSummary(id: 1, phone: 'fictional'),
    onlineOnly: true,
  );
}

class _Api extends ApiClient {
  _Api() : super(dio: Dio());
  final pending = Completer<NetworkResult<Map<String, dynamic>>>();
  int posts = 0;
  bool allowAttachmentPreflight = false;
  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) => query?['limit'] == 1 && allowAttachmentPreflight
      ? Future.value(const NetworkSuccess({'items': <dynamic>[]}))
      : pending.future;
  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    posts++;
    return const NetworkFailure(message: 'revoked', statusCode: 403);
  }
}

class _UnknownSendApi extends ApiClient {
  _UnknownSendApi() : super(dio: Dio());
  final bodies = <Map<String, dynamic>>[];
  bool committed = false;
  Completer<NetworkResult<Map<String, dynamic>>>? pollingRead;
  Completer<NetworkResult<Map<String, dynamic>>>? retryRead;
  int retryReads = 0;
  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (options?.headers?['Cache-Control'] == 'no-cache, no-store') {
      retryReads++;
      if (retryRead != null) return retryRead!.future;
    } else if (pollingRead != null) {
      return pollingRead!.future;
    }
    return NetworkSuccess({
    'items': [
      if (committed && bodies.isNotEmpty)
        {
          'id': 41,
          'sender_id': 1,
          'receiver_id': bodies.first['receiver_id'],
          'content': bodies.first['content'],
          'reply_to_message_id': bodies.first['reply_to_message_id'],
          'attachments': <dynamic>[],
          'client_message_id': bodies.first['client_message_id'],
        },
    ],
    });
  }
  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    bodies.add(Map<String, dynamic>.from(body as Map));
    return const NetworkFailure(
      message: 'upstream response lost',
      statusCode: 502,
    );
  }
}

class _Gateway implements SessionBoundChatMediaGateway {
  final uploaded = Completer<ChatMediaUploadResponse>();
  ChatAttachmentKind? pickedKind;
  @override
  Future<ChatPickedMedia?> pick(ChatAttachmentKind kind) async {
    pickedKind = kind;
    return ChatPickedMedia(
      path: 'fictional',
      name: kind == ChatAttachmentKind.video ? 'fixture.mp4' : 'fixture.png',
    );
  }

  @override
  Future<ChatMediaUploadResponse> upload(
    ChatAttachmentKind kind,
    ChatPickedMedia media,
  ) => uploaded.future;
  @override
  Future<ChatMediaUploadResponse> uploadForSession(
    ChatAttachmentKind kind,
    ChatPickedMedia media, {
    required bool Function() isCurrent,
    required CancelToken cancelToken,
  }) => uploaded.future;
}

class _MediaApi extends ApiClient {
  _MediaApi({this.leaseIssuedAt}) : super(dio: Dio());
  final DateTime? leaseIssuedAt;
  bool unavailable = false;
  bool includeImage = false;
  bool includeHistoricalAudio = false;
  int messageCount = 1;
  bool denied = false;
  bool denySend = false;
  bool? canSendAttachments;
  bool rejectAttachment = false;
  bool conflictAttachment = false;
  List<int> readbackAttachmentIds = const [];
  String roomKey = 'fictional-room';
  final bodies = <Map<String, dynamic>>[];
  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async => denied
      ? const NetworkFailure(message: 'fictional denied', statusCode: 403)
      : unavailable
      ? NetworkFailure(
          message: 'fictional offline',
          error: TimeoutException('fictional'),
        )
      : NetworkSuccess({
          'room_key': roomKey,
          if (canSendAttachments != null)
            'can_send_attachments': canSendAttachments,
          'offline_text_grant': syntheticOfflineTextGrant(
            roomKey,
            peerId: query?['peer_id'] as int? ?? 2,
            issuedAt: leaseIssuedAt,
          ),
          'items': [
            if (conflictAttachment && bodies.isNotEmpty)
              {
                'id': 99,
                'sender_id': 1,
                'receiver_id': bodies.first['receiver_id'],
                'content': bodies.first['content'],
                'client_message_id': bodies.first['client_message_id'],
                'reply_to_message_id': bodies.first['reply_to_message_id'],
                'attachments': [
                  for (final id in readbackAttachmentIds)
                    {
                      'media_asset': {'id': id},
                    },
                ],
              },
            for (var i = 0; i < messageCount; i++)
              {
                'id': i + 1,
                'room_id': 'fictional-room',
                'sender_id': 2,
                'is_read': true,
                'message_type': includeImage && i == 0 ? 'image' : 'text',
                'has_attachments': (includeImage && i == 0) ||
                    (includeHistoricalAudio && i == 1),
                'content': i == 0
                    ? 'retained conversation'
                    : 'later message $i',
                'attachments': [
                  if (includeImage && i == 0)
                    {
                      'media_asset': {'id': 42, 'media_type': 'image'},
                    },
                  if (includeHistoricalAudio && i == 1)
                    {
                      'media_asset': {'id': 43, 'media_type': 'audio', 'duration_ms': 1800},
                    },
                ],
              },
          ],
        });
  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path == '/api/v1/media') {
      return const NetworkFailure(message: 'fictional denied', statusCode: 403);
    }
    final data = Map<String, dynamic>.from(body as Map);
    bodies.add(data);
    if (conflictAttachment && data.containsKey('attachment_ids')) {
      return const NetworkFailure(
        message: 'message identity conflict',
        statusCode: 409,
        code: 'client_message_id_payload_mismatch',
      );
    }
    if (rejectAttachment && data.containsKey('attachment_ids')) {
      return const NetworkFailure(
        message: 'attachment unavailable',
        statusCode: 422,
        code: 'attachment_unavailable',
      );
    }
    if (denySend) {
      return const NetworkFailure(message: 'fictional denied', statusCode: 404);
    }
    return NetworkSuccess({
      'id': 9,
      'client_message_id': data['client_message_id'],
    });
  }
}

class _PresentedApi extends _MediaApi {
  final acknowledgements = <List<int>>[];
  int newest = 1;
  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path.startsWith('/api/v1/connections/')) {
      return const NetworkSuccess({
        'gates': {'live_read_allowed': true},
      });
    }
    return NetworkSuccess({
      'items': [
        for (var id = 1; id <= newest; id++)
          {
            'id': id,
            'sender_id': 2,
            'receiver_id': 1,
            'content': 'visible $id',
            'is_read': false,
            'attachments': <dynamic>[],
          },
      ],
      'has_more': false,
    });
  }

  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path == '/api/v1/messages/ack') {
      acknowledgements.add(
        List<int>.from((body as Map)['message_ids'] as List),
      );
      return const NetworkSuccess({'ok': true});
    }
    return super.post(
      path,
      body: body,
      cancelToken: cancelToken,
      query: query,
      options: options,
    );
  }
}

class _PickerResumeApi extends _MediaApi {
  bool holdHistory = false;
  final history = Completer<NetworkResult<Map<String, dynamic>>>();

  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) {
    if (holdHistory && query?['limit'] != 1) return history.future;
    return super.get(
      path,
      cancelToken: cancelToken,
      query: query,
      options: options,
    );
  }
}

class _RetryGateway implements SessionBoundChatMediaGateway {
  int picks = 0;
  int uploads = 0;
  Completer<ChatPickedMedia?>? picking;
  int? failureStatus = 422;
  Completer<ChatMediaUploadResponse>? pending;
  static const ready = ChatMediaUploadResponse(
    assetId: 42,
    publicUrl: null,
    status: 'ready',
  );
  @override
  Future<ChatPickedMedia?> pick(ChatAttachmentKind kind) async {
    picks++;
    if (picking != null) return picking!.future;
    return const ChatPickedMedia(path: 'fictional', name: 'fixture.png');
  }

  @override
  Future<ChatMediaUploadResponse> upload(
    ChatAttachmentKind kind,
    ChatPickedMedia media,
  ) => throw StateError('Unbound upload not used');
  @override
  Future<ChatMediaUploadResponse> uploadForSession(
    ChatAttachmentKind kind,
    ChatPickedMedia media, {
    required bool Function() isCurrent,
    required CancelToken cancelToken,
  }) async {
    uploads++;
    if (pending != null) return pending!.future;
    if (uploads == 1 && failureStatus != null) {
      throw ChatMediaGatewayException(statusCode: failureStatus);
    }
    return ready;
  }
}

class _DraftStore extends SyntheticPrivateStore {
  bool refuseDraftDelete = false;
  bool failDraftWrite = false;
  bool blockDraftDelete = false;
  Completer<void>? blockDelete;
  Completer<void>? deleteEntered;
  Completer<void>? blockWrite;
  Completer<void>? writeEntered;
  Completer<void>? offlineReadStarted;
  Completer<void>? releaseOfflineRead;

  @override
  Future<String?> read(String key) async {
    if (releaseOfflineRead != null &&
        key.endsWith(':live-chat%3A2') &&
        PrivateCacheService.forStorage(this).isOffline) {
      if (!offlineReadStarted!.isCompleted) offlineReadStarted!.complete();
      await releaseOfflineRead!.future;
    }
    return super.read(key);
  }

  bool draftKey(String key) => key.contains(':live-chat-draft%3A');
  @override
  Future<void> write(String key, String value) async {
    if (draftKey(key) && blockWrite != null) {
      if (!writeEntered!.isCompleted) writeEntered!.complete();
      await blockWrite!.future;
    }
    if (draftKey(key) && failDraftWrite) {
      throw StateError('fictional write failure');
    }
    await super.write(key, value);
  }

  @override
  Future<void> delete(String key) async {
    if (blockDelete != null &&
        (key.endsWith(':queue-blocker') ||
            (blockDraftDelete && draftKey(key)))) {
      deleteEntered!.complete();
      await blockDelete!.future;
    }
    if (draftKey(key) && refuseDraftDelete) return;
    await super.delete(key);
  }
}

class _ConfirmedVoiceApi extends ApiClient {
  _ConfirmedVoiceApi() : super(dio: Dio());
  final messageBodies = <Map<String, dynamic>>[];
  int mediaUploads = 0;
  int failedHistoryReads = 0;

  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path == '/api/v1/connections/2') {
      return const NetworkSuccess({
        'peer_id': 2,
        'gates': {'live_read_allowed': true, 'live_send_allowed': true},
      });
    }
    expect(path, '/api/v1/messages');
    if (messageBodies.isNotEmpty) {
      failedHistoryReads++;
      return const NetworkFailure(
        message: 'fixture history failure', statusCode: 500,
      );
    }
    return const NetworkSuccess({'items': <dynamic>[], 'has_more': false});
  }

  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path == '/api/v1/media') {
      mediaUploads++;
      final form = body! as FormData;
      expect(
        form.fields.singleWhere((entry) => entry.key == 'media_type').value,
        'audio',
      );
      return const NetworkSuccess({
        'asset': {'id': 77, 'media_type': 'audio', 'status': 'ready'},
      });
    }
    expect(path, '/api/v1/messages');
    final data = Map<String, dynamic>.from(body! as Map);
    messageBodies.add(data);
    return NetworkSuccess({
      'id': 200, 'client_message_id': data['client_message_id'],
    });
  }
}

Future<_DraftStore> _draftStore({String deviceId = 'draft-test-device'}) async {
  final secure = _DraftStore();
  final now = DateTime.now().toUtc();
  await PrivateCacheService.forStorage(secure).establishLogin(
    userId: 1,
    retention: {
      'user_id': 1,
      'device_id': deviceId,
      'session_id': 1,
      'login_at': now.toIso8601String(),
      'server_now': now.toIso8601String(),
      'online_expires_at': now.add(const Duration(days: 15)).toIso8601String(),
      'purge_at': now.add(const Duration(days: 30)).toIso8601String(),
    },
  );
  return secure;
}

class _PendingAckApi extends _MediaApi {
  final ack = Completer<NetworkResult<Map<String, dynamic>>>();
  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) {
    bodies.add(Map<String, dynamic>.from(body as Map));
    return ack.future;
  }
}

class _BlockApi extends _MediaApi {
  int blockPosts = 0;
  int blockReads = 0;
  bool readable = false;

  @override
  Future<NetworkResult<Map<String, dynamic>>> get(
    String path, {
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path != '/api/v1/moderation/blocks') {
      return super.get(path, cancelToken: cancelToken, query: query, options: options);
    }
    blockReads++;
    return readable
        ? const NetworkSuccess({'items': [{'blocked_user_id': 2}]})
        : const NetworkFailure(message: 'unavailable', statusCode: 503);
  }

  @override
  Future<NetworkResult<Map<String, dynamic>>> post(
    String path, {
    Object? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    if (path != '/api/v1/moderation/blocks') {
      return super.post(path, body: body, cancelToken: cancelToken, query: query, options: options);
    }
    expect(body, containsPair('blocked_user_id', 2));
    blockPosts++;
    denied = true;
    return const NetworkFailure(message: 'response lost', statusCode: 502);
  }
}

Future<void> _show(
  WidgetTester tester,
  ApiClient api, {
  ChatMediaGateway? gateway,
  Dio? dio,
  SyntheticPrivateStore? secureStore,
  int peerId = 2,
  double textScale = 1,
  bool onlineOnly = false,
}) async {
  final secure = secureStore ?? await syntheticPrivateLogin();
  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(secure),
      apiClientProvider.overrideWithValue(api),
      sessionProvider.overrideWith(onlineOnly ? _OnlineOnlySession.new : _Session.new),
      if (gateway != null)
        liveChatMediaGatewayProvider.overrideWithValue(gateway),
      if (dio != null) dioProvider.overrideWithValue(dio),
    ],
  );
  addTearDown(container.dispose);
  await container.read(sessionProvider.future);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: LiveChatPage(peerId: peerId),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

const _productionScope = bool.fromEnvironment('ELITESYNC_V2_PRODUCTION_RELEASE');

void main() {
  testWidgets('online-only registration can chat without retaining private data', (tester) async {
    final api = _MediaApi();
    final store = SyntheticPrivateStore();
    await _show(tester, api, secureStore: store, onlineOnly: true);
    await tester.pumpAndSettle();
    expect(find.text('retained conversation'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'online only');
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies.single['content'], 'online only');
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('retained conversation'), findsOneWidget);
    api.unavailable = true;
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('retained conversation'), findsNothing);
    expect(find.textContaining('网络连接中断'), findsOneWidget);
    expect(store.values, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Production preserves text and image while retiring call and voice controls', (tester) async {
    final api = _MediaApi()
      ..includeImage = true
      ..includeHistoricalAudio = true
      ..messageCount = 2;
    final gateway = _RetryGateway()..failureStatus = null;
    final dio = Dio()..interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        expect(options.path, '/api/v1/media/42/content');
        handler.resolve(Response<List<int>>(
          requestOptions: options,
          statusCode: 200,
          data: base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII='),
        ));
      },
    ));
    await _show(tester, api, dio: dio, gateway: gateway);
    await tester.pumpAndSettle();
    for (final tooltip in ['语音留言', '语音通话', '视频通话']) {
      expect(find.byTooltip(tooltip), findsNothing);
    }
    expect(find.textContaining('播放语音 '), findsNothing);
    expect(find.text('语音留言 · 本版本暂不可播放'), findsOneWidget);
    expect(find.text('retained conversation'), findsOneWidget);
    expect(find.byKey(const ValueKey('live-chat-image-42')), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'production fixture text');
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies.single['content'], 'production fixture text');
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    expect(gateway.picks, 1);
    expect(api.bodies.last['attachment_ids'], isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  }, skip: !_productionScope);

  testWidgets('Production direct audio widgets expose no tools or native calls', (tester) async {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const voice = MethodChannel('elitesync/voice_memo');
    const permission = MethodChannel('flutter.baseflow.com/permissions/methods');
    final calls = <String>[];
    for (final channel in [voice, permission]) {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Column(children: [
        VoiceMemoPanel(peerId: 2, onSend: (_) async => throw StateError('Unexpected send')),
        const PrivateAudioPlayer(assetId: 43),
      ])),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('本版本暂不提供语音留言。'), findsNWidgets(2));
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
    expect(calls, isEmpty);
    expect(tester.takeException(), isNull);
  }, skip: !_productionScope);
  testWidgets('Block with an unknown result reads authority before allowing another write', (
    tester,
  ) async {
    final api = _BlockApi();
    await _show(tester, api);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('拉黑账号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(api.blockPosts, 0);
    await tester.tap(find.byTooltip('拉黑账号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认拉黑'));
    await tester.pumpAndSettle();
    expect(api.blockPosts, 1);
    expect(api.blockReads, 1);
    expect(find.text('拉黑结果尚未确认，请先核对服务器记录。'), findsOneWidget);
    final picture = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == '发送图片',
    );
    expect(tester.widget<IconButton>(picture).onPressed, isNull);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, '发送')).onPressed, isNull);
    api.readable = true;
    await tester.tap(find.text('核对拉黑结果'));
    await tester.pumpAndSettle();
    expect(api.blockPosts, 1);
    expect(api.blockReads, 2);
    expect(find.text('已拉黑，当前无法读取或继续此对话。'), findsOneWidget);
    final video = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == '发送短视频',
    );
    expect(tester.widget<IconButton>(video).onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Narrow large-text chat keeps title and all five actions reachable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _show(tester, _MediaApi(), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(tester.renderObject<RenderParagraph>(find.text('对话')).didExceedMaxLines, isFalse);
      for (final action in ['搜索当前会话', '语音留言', '刷新对话', '语音通话', '视频通话']) {
        expect(find.byTooltip(action), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('confirmed voice send closes panel even when following history read fails', (tester) async {
    // The native status and media upload are named fixtures. This verifies the
    // real LiveChatPage callback and persistence acknowledgement, not recording.
    final directory = Directory.systemTemp.createTempSync(
      'elitesync-voice-widget-',
    );
    final preview = File('${directory.path}/fixture-preview.m4a')
      ..writeAsBytesSync([1, 2, 3, 4]);
    addTearDown(() {
      if (preview.existsSync()) preview.deleteSync();
      directory.deleteSync();
    });
    const channel = MethodChannel('elitesync/voice_memo');
    var released = 0;
    var hasPreview = true;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'release') {
        released++;
        hasPreview = false;
      }
      return <String, Object?>{
        'recording': false,
        'previewPath': hasPreview ? preview.path : null,
        'durationMs': hasPreview ? 2000 : 0,
        'sizeBytes': hasPreview ? 4 : 0,
        'recordingElapsedMs': 0,
        'playbackState': 'idle',
        'positionMs': 0,
        'playbackDurationMs': 0,
        'errorCode': null,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final api = _ConfirmedVoiceApi();
    await _show(tester, api);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('语音留言'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.byType(VoiceMemoPanel), findsOneWidget);
    expect(find.text('时长 2.0秒'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('确认发送语音'));
      // MultipartFile.fromFile reads this test-owned fixture on the real IO loop.
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    for (var wait = 0;
        wait < 20 && find.byType(VoiceMemoPanel).evaluate().isNotEmpty;
        wait++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(api.mediaUploads, 1);
    final panelText = tester.widgetList<Text>(find.descendant(
      of: find.byType(VoiceMemoPanel), matching: find.byType(Text),
    )).map((text) => text.data).join(' | ');
    expect(api.messageBodies, hasLength(1), reason: panelText);
    expect(api.messageBodies.single['attachment_ids'], [77]);
    expect(
      api.messageBodies.single['client_message_id'],
      matches(RegExp(r'^[0-9a-f-]{36}$')),
    );
    expect(api.failedHistoryReads, greaterThanOrEqualTo(1));
    expect(find.byType(VoiceMemoPanel), findsNothing, reason: panelText);
    expect(released, 1);
    expect(find.text('重试发送语音'), findsNothing);
    expect(find.textContaining('消息尚未确认'), findsNothing);
    expect(find.text('使用原消息编号重试'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(api.messageBodies, hasLength(1));
    expect(api.mediaUploads, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('voice memo cannot open while an explicit draft save is pending', (tester) async {
    final secure = await _draftStore();
    await _show(tester, _MediaApi(), secureStore: secure);
    await tester.pumpAndSettle();
    final button = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == '语音留言',
    );
    expect(tester.widget<IconButton>(button).onPressed, isNotNull);
    secure.blockWrite = Completer();
    secure.writeEntered = Completer();
    addTearDown(() {
      if (!secure.blockWrite!.isCompleted) secure.blockWrite!.complete();
    });
    await tester.enterText(find.byType(TextField), 'fixture pending private draft');
    await tester.tap(find.text('保存草稿'));
    await tester.pump();
    await secure.writeEntered!.future;
    expect(tester.widget<IconButton>(button).onPressed, isNull);
    await tester.tap(button);
    await tester.pump();
    expect(find.byType(VoiceMemoPanel), findsNothing);
    secure.blockWrite!.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(button).onPressed, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('only the presented foreground conversation ACKs inbound IDs', (
    tester,
  ) async {
    final api = _PresentedApi();
    await _show(tester, api);
    await tester.pumpAndSettle();
    expect(api.acknowledgements, [
      [1],
    ]);
    await tester.tap(find.byTooltip('搜索当前会话'));
    await tester.pumpAndSettle();
    api.newest = 2;
    await tester.enterText(find.byType(TextField), 'visible');
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(api.acknowledgements, [
      [1],
    ]);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(api.acknowledgements, [
      [1],
      [2],
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  for (final kind in ChatAttachmentKind.values) {
    testWidgets(
      'native ${kind.name} picker resumes with a saved draft before history finishes',
      (tester) async {
        final api = _PickerResumeApi();
        final gateway = _RetryGateway()
          ..picking = Completer()
          ..failureStatus = null;
        await _show(tester, api, gateway: gateway);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'saved media caption');
        await tester.tap(find.text('保存草稿'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byTooltip(kind == ChatAttachmentKind.image ? '发送图片' : '发送短视频'),
        );
        await tester.pumpAndSettle();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        api.holdHistory = true;
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        gateway.picking!.complete(
          ChatPickedMedia(path: 'fictional', name: 'fixture.${kind.name}'),
        );
        await tester.pumpAndSettle();
        expect(gateway.uploads, 1);
        expect(api.bodies, hasLength(1));
        expect(api.bodies.single['content'], 'saved media caption');
        expect(api.bodies.single['attachment_ids'], [42]);
        api.history.complete(const NetworkSuccess({'items': <dynamic>[]}));
        await tester.pumpAndSettle();
        expect(api.bodies, hasLength(1));
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'slow initial read cannot overwrite an existing unknown submission',
    (tester) async {
      final secure = await syntheticPrivateLogin();
      final first = _UnknownSendApi();
      await _show(tester, first, secureStore: secure);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'original pending text');
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      final original = first.bodies.single;
      await tester.pumpWidget(const SizedBox());
      PrivateCacheService.forStorage(secure).beginOnlineRevalidation();
      final slow = _Api();
      final gateway = _RetryGateway();
      await _show(tester, slow, secureStore: secure, gateway: gateway);
      await tester.enterText(
        find.byType(TextField),
        'must not replace pending',
      );
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(slow.posts, 0);
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pumpAndSettle();
      expect(gateway.picks, 0);
      expect(slow.posts, 0);
      final key = secure.values.keys.singleWhere(
        (key) => key.endsWith(':live-chat-draft%3A2'),
      );
      final stored = jsonDecode(
        secure.values[key]!,
      )['value']['pending_attempt'];
      expect(stored['client_message_id'], original['client_message_id']);
      expect(stored['content'], original['content']);
      slow.pending.complete(const NetworkSuccess({'items': <dynamic>[]}));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'original pending text',
      );
      expect(find.text('使用原消息编号重试'), findsOneWidget);
      expect(slow.posts, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('unknown send reopens only as the same immutable manual retry', (
    tester,
  ) async {
    final secure = await syntheticPrivateLogin();
    final api = _UnknownSendApi();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'retain original submission',
    );
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    PrivateCacheService.forStorage(secure).beginOnlineRevalidation();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'retain original submission',
    );
    await tester.tap(find.text('使用原消息编号重试'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(2));
    expect(api.bodies[1], api.bodies[0]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'clearing draft disables attachments and calls until completion',
    (tester) async {
      final secure = await _draftStore();
      final api = _MediaApi();
      final gateway = _RetryGateway();
      await _show(tester, api, secureStore: secure, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'do not send cleared text',
      );
      await tester.tap(find.text('保存草稿'));
      await tester.pumpAndSettle();
      secure.blockDraftDelete = true;
      secure.blockDelete = Completer();
      secure.deleteEntered = Completer();
      await tester.tap(find.text('清除草稿'));
      await tester.pump();
      await secure.deleteEntered!.future;
      for (final tip in ['发送图片', '发送短视频', '语音通话', '视频通话']) {
        expect(
          tester
              .widget<IconButton>(
                find.byWidgetPredicate(
                  (widget) => widget is IconButton && widget.tooltip == tip,
                ),
              )
              .onPressed,
          isNull,
        );
      }
      expect(gateway.picks, 0);
      expect(api.bodies, isEmpty);
      secure.blockDelete!.complete();
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('submission receipt failure means no message was dispatched', (
    tester,
  ) async {
    final secure = await _draftStore();
    final api = _MediaApi();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'not dispatched');
    secure.failDraftWrite = true;
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies, isEmpty);
    expect(find.textContaining('消息尚未发送'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'acknowledged send with failed draft deletion stays confirmed and locked',
    (tester) async {
      final secure = await _draftStore();
      final api = _MediaApi();
      await _show(tester, api, secureStore: secure);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'server confirms once');
      secure.refuseDraftDelete = true;
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(api.bodies, hasLength(1));
      expect(find.textContaining('消息已确认，但本机草稿清理未完成'), findsOneWidget);
      expect(find.text('使用原消息编号重试'), findsNothing);
      expect(PrivateCacheService.forStorage(secure).isUnlocked, isFalse);
      expect(find.byType(TextField), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await _show(tester, api, secureStore: secure);
      await tester.pumpAndSettle();
      expect(api.bodies, hasLength(1));
      expect(find.byType(TextField), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('superseded queued ack cleanup cannot report draft removed', (
    tester,
  ) async {
    final secure = await _draftStore();
    final api = _PendingAckApi();
    final cache = PrivateCacheService.forStorage(secure);
    await cache.saveAuthorized('queue-blocker', {'text': 'blocker'});
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'queue-bound submission');
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    secure.blockDelete = Completer();
    secure.deleteEntered = Completer();
    final blocked = cache.removeObject('queue-blocker');
    await secure.deleteEntered!.future;
    api.ack.complete(
      NetworkSuccess({
        'id': 9,
        'client_message_id': api.bodies.single['client_message_id'],
      }),
    );
    await tester.pump();
    cache.revokeObject('another-context');
    secure.blockDelete!.complete();
    await blocked;
    await tester.pumpAndSettle();
    expect(find.textContaining('消息已确认，但本机草稿清理未完成'), findsOneWidget);
    expect(cache.isUnlocked, isFalse);
    expect(api.bodies, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('saved draft is peer scoped and denied reads never reveal it', (
    tester,
  ) async {
    final secure = await syntheticPrivateLogin();
    final api = _MediaApi();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'only peer two');
    await tester.tap(find.text('保存草稿'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await _show(tester, api, secureStore: secure, peerId: 3);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    await tester.pumpWidget(const SizedBox());
    api.denied = true;
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, '保存草稿'))
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
    api.denied = false;
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'only peer two',
    );
    expect(api.bodies, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('confirmed send denial closes the offline text grant', (
    tester,
  ) async {
    final secure = await syntheticPrivateLogin();
    final api = _MediaApi()..denySend = true;
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(find.text('retained conversation'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'synthetic unsent text');
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    api.unavailable = true;
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(find.text('retained conversation'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a picker selection is discarded when the same peer changes room', (
    tester,
  ) async {
    final api = _MediaApi();
    final gateway = _RetryGateway()
      ..picking = Completer()
      ..failureStatus = null;
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    expect(gateway.picks, 1);
    api.roomKey = 'new-fictional-room';
    gateway.picking!.complete(
      const ChatPickedMedia(path: 'fictional', name: 'prior-room.png'),
    );
    await tester.pumpAndSettle();
    expect(gateway.uploads, 0);
    expect(api.bodies, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('offline grant limits the conversation to downloaded text', (
    tester,
  ) async {
    final secure = await syntheticPrivateLogin();
    final api = _MediaApi();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'offline saved text');
    await tester.tap(find.text('保存草稿'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    api.unavailable = true;
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    final editor = tester.widget<EditableText>(find.byType(EditableText));
    expect(editor.controller.text, isEmpty);
    expect(find.text('retained conversation'), findsOneWidget);
    expect(field.readOnly, isTrue);
    for (final label in ['保存草稿', '清除草稿', '发送']) {
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, label))
            .onPressed,
        isNull,
      );
    }
    expect(api.bodies, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('media transport failure preserves only the new text grant', (
    tester,
  ) async {
    final issuedAt = DateTime.utc(2026, 11, 27);
    final secure = await syntheticPrivateLogin(fixedTime: issuedAt);
    final api = _MediaApi(leaseIssuedAt: issuedAt)
      ..includeImage = true
      ..messageCount = 2;
    Object? attachmentError;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (attachmentError != null) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.unknown,
                  error: attachmentError,
                ),
              );
              return;
            }
            handler.resolve(
              Response<List<int>>(
                requestOptions: options,
                statusCode: 200,
                data: base64Decode(
                  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=',
                ),
              ),
            );
          },
        ),
      );
    await _show(tester, api, dio: dio, secureStore: secure);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);

    for (final error in const [
      SocketException('Connection reset by peer'),
      HttpException('Connection closed while receiving data'),
    ]) {
      attachmentError = error;
      await tester.tap(find.byTooltip('刷新对话'));
      await tester.pumpAndSettle();
      expect(find.text('later message 1'), findsOneWidget);
      expect(find.text('retained conversation'), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    }

    api.denied = true;
    await tester.tap(find.byTooltip('刷新对话'));
    await tester.pumpAndSettle();
    expect(find.text('later message 1'), findsNothing);
    api
      ..denied = false
      ..unavailable = true;
    await tester.tap(find.byTooltip('刷新对话'));
    await tester.pumpAndSettle();
    expect(find.text('later message 1'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'confirmed send removes saved draft and never resends on reopen',
    (tester) async {
      final secure = await syntheticPrivateLogin();
      final api = _MediaApi();
      await _show(tester, api, secureStore: secure);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'explicitly sent text');
      await tester.tap(find.text('保存草稿'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(api.bodies, hasLength(1));
      await tester.pumpWidget(const SizedBox());
      await _show(tester, api, secureStore: secure);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(api.bodies, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('explicit private draft restores after current read and clears', (
    tester,
  ) async {
    final secure = await syntheticPrivateLogin();
    final api = _MediaApi();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '明确保存的本人草稿');
    await tester.tap(find.text('保存草稿'));
    await tester.pumpAndSettle();
    expect(find.text('草稿已加密保存在本机，尚未发送。'), findsOneWidget);
    expect(api.bodies, isEmpty);
    await tester.pumpWidget(const SizedBox());
    PrivateCacheService.forStorage(secure).beginOnlineRevalidation();
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '明确保存的本人草稿',
    );
    await tester.tap(find.text('清除草稿'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    await tester.pumpWidget(const SizedBox());
    await _show(tester, api, secureStore: secure);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(api.bodies, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chat poll denial removes and evicts the peer avatar', (
    tester,
  ) async {
    final api = _MediaApi();
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/api/v1/avatars/2') {
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'revision': 1,
                    'avatar': {
                      'owner_user_id': 2,
                      'revision': 1,
                      'content_path': '/api/v1/avatars/2/1',
                    },
                  },
                ),
              );
            } else {
              handler.resolve(
                Response<List<int>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: base64Decode(
                    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=',
                  ),
                ),
              );
            }
          },
        ),
      );
    final secure = await syntheticPrivateLogin();
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(secure),
        apiClientProvider.overrideWithValue(api),
        sessionProvider.overrideWith(_AvatarSession.new),
        avatarApiProvider.overrideWithValue(AvatarApi(dio)),
        appEnvProvider.overrideWithValue(
          const AppEnv(
            flavor: AppFlavor.dev,
            appName: 'fixture',
            apiBaseUrl: 'https://fixture.invalid',
            useMockData: false,
            useMockChat: true,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light, home: const LiveChatPage(peerId: 2)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AuthenticatedAvatar), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    final oldImage = tester.widget<Image>(find.byType(Image)).image;
    api.denied = true;
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('当前无法读取对话'), findsOneWidget);
    expect(find.byType(AuthenticatedAvatar), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(
      (await oldImage.obtainCacheStatus(
        configuration: ImageConfiguration.empty,
      ))?.tracked,
      isFalse,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'manual chat refresh reauthorizes a removed avatar without polling downloads',
    (tester) async {
      final api = _MediaApi();
      var hasAvatar = true;
      var metadataReads = 0;
      var contentReads = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.path == '/api/v1/avatars/2') {
                metadataReads++;
                handler.resolve(
                  Response<Map<String, dynamic>>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'revision': hasAvatar ? 1 : 2,
                      'avatar': hasAvatar
                          ? {
                              'owner_user_id': 2,
                              'revision': 1,
                              'content_path': '/api/v1/avatars/2/1',
                            }
                          : null,
                    },
                  ),
                );
              } else {
                contentReads++;
                handler.resolve(
                  Response<List<int>>(
                    requestOptions: options,
                    statusCode: 200,
                    data: base64Decode(
                      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=',
                    ),
                  ),
                );
              }
            },
          ),
        );
      final secure = await syntheticPrivateLogin();
      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(secure),
          apiClientProvider.overrideWithValue(api),
          sessionProvider.overrideWith(_AvatarSession.new),
          avatarApiProvider.overrideWithValue(AvatarApi(dio)),
          appEnvProvider.overrideWithValue(
            const AppEnv(
              flavor: AppFlavor.dev,
              appName: 'fixture',
              apiBaseUrl: 'https://fixture.invalid',
              useMockData: false,
              useMockChat: true,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: AppTheme.light, home: const LiveChatPage(peerId: 2)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AuthenticatedAvatar), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      final oldImage = tester.widget<Image>(find.byType(Image)).image;
      expect(metadataReads, 1);
      expect(contentReads, 1);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(metadataReads, 1);
      expect(contentReads, 1);
      hasAvatar = false;
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.text('retained conversation'), findsOneWidget);
      expect(find.byType(AuthenticatedAvatar), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(metadataReads, 2);
      expect(contentReads, 1);
      expect(find.byTooltip('刷新对话'), findsOneWidget);
      expect(
        (await oldImage.obtainCacheStatus(
          configuration: ImageConfiguration.empty,
        ))?.tracked,
        isFalse,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'authorized image opens zoomable preview, back closes it and denial removes it',
    (tester) async {
      final api = _MediaApi()
        ..includeImage = true
        ..messageCount = 20;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.resolve(
                Response<List<int>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: base64Decode(
                    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=',
                  ),
                ),
              );
            },
          ),
        );
      await _show(tester, api, dio: dio);
      await tester.pumpAndSettle();
      final image = find.byKey(const ValueKey('live-chat-image-42'));
      await tester.scrollUntilVisible(
        image,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(image), alignment: 0.4);
      await tester.pumpAndSettle();
      final positionBeforePreview = tester.getTopLeft(image).dy;
      final thumbnail = tester.widget<Image>(
        find.descendant(of: image, matching: find.byType(Image)),
      ).image;
      expect(
        (await thumbnail.obtainCacheStatus(
          configuration: ImageConfiguration.empty,
        ))?.tracked,
        isTrue,
      );
      await tester.tap(image);
      await tester.pumpAndSettle();
      expect(find.text('图片预览'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      final previewSize = tester.getSize(find.byType(Image));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('图片预览'), findsNothing);
      expect(find.text('retained conversation'), findsOneWidget);
      expect(tester.getTopLeft(image).dy, closeTo(positionBeforePreview, 1));
      expect(previewSize.width, greaterThan(300));
      await tester.tap(find.byTooltip('刷新对话'));
      await tester.pumpAndSettle();
      expect(
        (await thumbnail.obtainCacheStatus(
          configuration: ImageConfiguration.empty,
        ))?.tracked,
        isFalse,
      );
      await tester.tap(image);
      await tester.pumpAndSettle();
      final preview = tester.widget<Image>(find.byType(Image)).image;
      api.denied = true;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('图片预览'), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.textContaining('当前无法读取对话'), findsOneWidget);
      expect(
        (await preview.obtainCacheStatus(
          configuration: ImageConfiguration.empty,
        ))?.tracked,
        isFalse,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('transport loss removes photo preview before secure text read', (
    tester,
  ) async {
    final api = _MediaApi()
      ..includeImage = true
      ..messageCount = 2;
    final secure = await _draftStore(deviceId: 'synthetic-widget-device');
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response<List<int>>(
              requestOptions: options,
              statusCode: 200,
              data: base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=',
              ),
            ),
          ),
        ),
      );
    await _show(tester, api, dio: dio, secureStore: secure);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('live-chat-image-42')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);

    secure.offlineReadStarted = Completer();
    secure.releaseOfflineRead = Completer();
    api.unavailable = true;
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(secure.offlineReadStarted!.isCompleted, isTrue);
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);

    secure.releaseOfflineRead!.complete();
    await tester.pumpAndSettle();
    expect(find.text('later message 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a picker result cannot adopt the newly opened peer epoch', (
    tester,
  ) async {
    final api = _MediaApi();
    final gateway = _RetryGateway()
      ..picking = Completer()
      ..failureStatus = null;
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LiveChatPage)),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light, home: const LiveChatPage(peerId: 3)),
      ),
    );
    await tester.pumpAndSettle();
    gateway.picking!.complete(
      const ChatPickedMedia(path: 'fictional', name: 'old-peer.png'),
    );
    await tester.pumpAndSettle();
    expect(gateway.uploads, 0);
    expect(api.bodies, isEmpty);
    expect(find.text('重试上传'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'recovery cannot reopen retry or remove while the original upload is pending',
    (tester) async {
      final api = _MediaApi();
      final gateway = _RetryGateway()..pending = Completer();
      await _show(tester, api, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pumpAndSettle();
      api.unavailable = true;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      api.unavailable = false;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('重试上传'), findsNothing);
      expect(find.text('移除附件'), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
      expect(gateway.uploads, 1);
      expect(api.bodies, isEmpty);
      gateway.pending!.complete(_RetryGateway.ready);
      await tester.pumpAndSettle();
      expect(gateway.uploads, 1);
      expect(api.bodies, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    },
  );

  test(
    'platform gateway preserves a rejected upload status for page handling',
    () async {
      final gateway = PlatformChatMediaGateway(
        apiClient: _MediaApi(),
        formBuilder:
            ({
              required String mediaType,
              required String filePath,
              required String fileName,
              required Map<String, dynamic> metadata,
            }) async => FormData(),
      );
      await expectLater(
        gateway.uploadForSession(
          ChatAttachmentKind.image,
          const ChatPickedMedia(path: 'fictional', name: 'fixture.png'),
          isCurrent: () => true,
          cancelToken: CancelToken(),
        ),
        throwsA(
          isA<ChatMediaGatewayException>().having(
            (e) => e.statusCode,
            'status',
            403,
          ),
        ),
      );
    },
  );

  test('private image retries rebuild the form with the same upload id', () async {
    final forms = <FormData>[];
    final gateway = PlatformChatMediaGateway(
      apiClient: _MediaApi(),
      formBuilder: ({
        required String mediaType,
        required String filePath,
        required String fileName,
        required Map<String, dynamic> metadata,
      }) async {
        final form = FormData();
        forms.add(form);
        return form;
      },
    );
    const pick = ChatPickedMedia(
      path: 'fictional',
      name: 'fixture.png',
      clientUploadId: '047cd735-bd7a-4daa-9bb7-7a55b44b8334',
    );
    for (var attempt = 0; attempt < 2; attempt++) {
      await expectLater(
        gateway.uploadForSession(
          ChatAttachmentKind.image,
          pick,
          isCurrent: () => true,
          cancelToken: CancelToken(),
        ),
        throwsA(isA<ChatMediaGatewayException>()),
      );
    }
    expect(forms, hasLength(2));
    expect(identical(forms[0], forms[1]), isFalse);
    for (final form in forms) {
      expect(Map.fromEntries(form.fields)['client_upload_id'], pick.clientUploadId);
    }
  });

  testWidgets('a late upload cannot be sent to a newly opened peer', (
    tester,
  ) async {
    final api = _MediaApi();
    final gateway = _RetryGateway()..pending = Completer();
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    final oldState = tester.state(find.byType(LiveChatPage));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LiveChatPage)),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light, home: const LiveChatPage(peerId: 3)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      identical(oldState, tester.state(find.byType(LiveChatPage))),
      isTrue,
    );
    gateway.pending!.complete(_RetryGateway.ready);
    await tester.pumpAndSettle();
    expect(api.bodies, isEmpty);
    expect(find.text('重试上传'), findsNothing);
    expect(find.text('重试发送附件'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'upload failure retains conversation and draft; explicit retry reuses selected file',
    (tester) async {
      final api = _MediaApi();
      final gateway = _RetryGateway()..pending = Completer();
      await _show(tester, api, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'caption before upload');
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pumpAndSettle();
      expect(find.text('正在上传图片，请稍候…'), findsOneWidget);
      expect(api.bodies, isEmpty);
      gateway.pending!.completeError(
        const ChatMediaGatewayException(statusCode: 422),
      );
      await tester.pumpAndSettle();
      expect(find.text('retained conversation'), findsOneWidget);
      expect(find.text('caption before upload'), findsOneWidget);
      expect(find.text('重试上传'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).readOnly,
        isFalse,
      );
      await tester.enterText(find.byType(TextField), 'caption after failure');
      gateway.pending = null;
      await tester.tap(find.text('重试上传'));
      await tester.pumpAndSettle();
      expect(gateway.picks, 1);
      expect(gateway.uploads, 2);
      expect(api.bodies.single['attachment_ids'], [42]);
      expect(api.bodies.single['content'], 'caption after failure');
      expect(find.text('重试上传'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('removing failed media preserves text and restores normal send', (
    tester,
  ) async {
    final api = _MediaApi();
    final gateway = _RetryGateway();
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'text kept after removing media',
    );
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('移除附件'));
    await tester.pumpAndSettle();
    expect(find.text('text kept after removing media'), findsOneWidget);
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies.single['content'], 'text kept after removing media');
    expect(api.bodies.single.containsKey('attachment_ids'), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'revoked upload clears retained content instead of offering unsafe retry',
    (tester) async {
      final api = _MediaApi();
      final gateway = _RetryGateway()..failureStatus = 403;
      await _show(tester, api, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'revoked caption');
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pumpAndSettle();
      expect(find.text('retained conversation'), findsNothing);
      expect(find.text('revoked caption'), findsNothing);
      expect(find.text('重试上传'), findsNothing);
      expect(api.bodies, isEmpty);
      expect(find.textContaining('当前无法发送附件'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'uploaded asset waits offline and explicit send retry does not upload again',
    (tester) async {
      final api = _MediaApi();
      final gateway = _RetryGateway()..pending = Completer();
      await _show(tester, api, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pumpAndSettle();
      api.unavailable = true;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      gateway.pending!.complete(_RetryGateway.ready);
      await tester.pumpAndSettle();
      expect(api.bodies, isEmpty);
      api.unavailable = false;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(api.bodies, isEmpty);
      await tester.tap(find.text('重试发送附件'));
      await tester.pumpAndSettle();
      expect(gateway.uploads, 1);
      expect(gateway.picks, 1);
      expect(api.bodies.single['attachment_ids'], [42]);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('text-only capability blocks the picker but allows text', (
    tester,
  ) async {
    final api = _MediaApi()..canSendAttachments = false;
    final gateway = _RetryGateway()..failureStatus = null;
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    expect(find.text('当前对话仅支持文字消息。'), findsOneWidget);
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    expect(gateway.picks, 0);
    expect(gateway.uploads, 0);
    await tester.enterText(find.byType(TextField), 'still text');
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies.single['content'], 'still text');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('terminal attachment 422 can be discarded across refresh', (
    tester,
  ) async {
    final api = _MediaApi()..rejectAttachment = true;
    final gateway = _RetryGateway()..failureStatus = null;
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'caption kept');
    await tester.tap(find.byTooltip('发送图片'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('刷新对话'));
    await tester.pumpAndSettle();
    expect(find.text('使用原消息编号重试'), findsNothing);
    final discard = find.text('取消本次附件发送');
    expect(discard, findsOneWidget);
    await tester.tap(discard);
    await tester.pumpAndSettle();
    expect(find.text('caption kept'), findsOneWidget);
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(2));
    expect(api.bodies.last['content'], 'caption kept');
    expect(api.bodies.last['attachment_ids'], isNull);
    expect(
      api.bodies.last['client_message_id'],
      isNot(api.bodies.first['client_message_id']),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'attachment identity conflict cannot be discarded or acknowledged',
    (tester) async {
      final api = _MediaApi()
        ..conflictAttachment = true
        ..readbackAttachmentIds = [999];
      final gateway = _RetryGateway()..failureStatus = null;
      await _show(tester, api, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'original caption');
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pumpAndSettle();

      final reconcile = find.text('重新核对服务器');
      expect(reconcile, findsOneWidget);
      expect(find.text('取消本次附件发送'), findsNothing);
      await tester.tap(reconcile);
      await tester.pumpAndSettle();

      expect(api.bodies, hasLength(1));
      expect(reconcile, findsOneWidget);
      expect(find.text('消息已确认发送'), findsNothing);
      expect(find.text('取消本次附件发送'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'original caption',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('502 after possible commit retries same logical message key', (
    tester,
  ) async {
    final api = _UnknownSendApi();
    await _show(tester, api);
    await tester.enterText(
      find.byType(TextField),
      'synthetic unchanged payload',
    );
    await tester.tap(find.text('发送'));
    await tester.pump();
    await tester.pump();
    expect(api.bodies.length, 1);
    expect(find.textContaining('发送结果尚未确认'), findsOneWidget);
    await tester.tap(find.text('使用原消息编号重试'));
    await tester.pump();
    await tester.pump();
    expect(api.bodies.length, 2);
    expect(
      api.bodies[1]['client_message_id'],
      api.bodies[0]['client_message_id'],
    );
    expect(api.bodies[1]['content'], api.bodies[0]['content']);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('committed message is recovered by readback without a second POST', (
    tester,
  ) async {
    final api = _UnknownSendApi();
    await _show(tester, api);
    await tester.enterText(find.byType(TextField), 'fixture already committed');
    await tester.tap(find.text('发送'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    api.committed = true;
    await tester.tap(find.text('使用原消息编号重试'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    expect(find.text('消息已确认发送'), findsOneWidget);
    expect(find.text('使用原消息编号重试'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  for (final stop in ['read failure', 'account switch', 'block', 'background']) {
    testWidgets('fresh UNKNOWN read gates replay during $stop', (tester) async {
      final api = _UnknownSendApi();
      await _show(tester, api);
      await tester.enterText(find.byType(TextField), 'immutable fixture');
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(api.bodies, hasLength(1));
      api.pollingRead = Completer();
      await tester.tap(find.byTooltip('刷新对话'));
      await tester.pump();
      api.retryRead = Completer();
      final retry = find.text('使用原消息编号重试');
      await tester.tap(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(api.retryReads, 1);
      expect(api.bodies, hasLength(1));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LiveChatPage)),
      );
      switch (stop) {
        case 'account switch':
          (container.read(sessionProvider.notifier) as _Session).relogin();
        case 'block':
          container.read(relationshipAuthorityEpochProvider.notifier).invalidate();
        case 'background':
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      }
      api.retryRead!.complete(
        stop == 'read failure'
            ? const NetworkFailure(message: 'timeout', statusCode: 503)
            : const NetworkSuccess({'items': []}),
      );
      await tester.pumpAndSettle();
      expect(api.bodies, hasLength(1));
      if (stop == 'read failure') {
        expect(find.text('重新核对服务器'), findsOneWidget);
        api.retryRead = null;
        await tester.tap(find.text('重新核对服务器'));
        await tester.pumpAndSettle();
        expect(api.retryReads, 2);
        expect(api.bodies, hasLength(2));
        expect(api.bodies.last, api.bodies.first);
      }
      api.pollingRead!.complete(const NetworkSuccess({'items': []}));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      if (stop == 'background') {
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      }
    });
  }
  testWidgets(
    'video attachment waits for real ready upload before message dispatch',
    (tester) async {
      final api = _Api()..allowAttachmentPreflight = true;
      final gateway = _Gateway();
      api.pending.complete(const NetworkSuccess({
        'items': <dynamic>[],
        'can_send_attachments': true,
      }));
      await _show(tester, api, gateway: gateway);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('发送短视频'));
      await tester.pump();
      expect(gateway.pickedKind, ChatAttachmentKind.video);
      expect(api.posts, 0);
      gateway.uploaded.complete(
        const ChatMediaUploadResponse(
          assetId: 42,
          publicUrl: '/api/v1/media/42/content',
          status: 'ready',
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(api.posts, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('processing video never becomes a sendable local ready asset', (
    tester,
  ) async {
    final api = _Api()..allowAttachmentPreflight = true;
    final gateway = _Gateway();
    api.pending.complete(const NetworkSuccess({
      'items': <dynamic>[],
      'can_send_attachments': true,
    }));
    await _show(tester, api, gateway: gateway);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('发送短视频'));
    await tester.pump();
    gateway.uploaded.complete(
      const ChatMediaUploadResponse(
        assetId: 42,
        publicUrl: '/api/v1/media/42/content',
        status: 'processing',
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(api.posts, 0);
    expect(find.textContaining('附件上传或处理未完成'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'session switch during message token await dispatches no message',
    (tester) async {
      final entered = Completer<void>();
      final token = Completer<String?>();
      int tokenReads = 0;
      int posts = 0;
      final dio = Dio();
      dio.interceptors.add(
        AuthInterceptor(
          accessTokenProvider: () {
            tokenReads++;
            if (tokenReads == 1) return Future.value('test-fixture-only');
            if (!entered.isCompleted) entered.complete();
            return token.future;
          },
        ),
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            if (request.method == 'POST') posts++;
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: <String, dynamic>{'items': <dynamic>[]},
              ),
            );
          },
        ),
      );
      await _show(tester, ApiClient(dio: dio));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      await tester.pumpAndSettle();
      expect(tokenReads, 1);
      await tester.enterText(find.byType(TextField), '旧账户待发送');
      await tester.tap(find.text('发送'));
      await tester.pump();
      for (var i = 0; i < 10 && !entered.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(entered.isCompleted, isTrue);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LiveChatPage)),
      );
      (container.read(sessionProvider.notifier) as _Session).relogin();
      await tester.pump();
      token.complete('test-new-fixture-only');
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      await tester.pumpAndSettle();
      expect(posts, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test('session switch during form preparation sends no upload', () async {
    final api = _Api();
    final form = Completer<FormData>();
    bool current = true;
    final gateway = PlatformChatMediaGateway(
      apiClient: api,
      formBuilder:
          ({
            required mediaType,
            required filePath,
            required fileName,
            required metadata,
          }) => form.future,
    );
    final upload = gateway.uploadForSession(
      ChatAttachmentKind.image,
      const ChatPickedMedia(path: 'fixture', name: 'fixture.png'),
      isCurrent: () => current,
      cancelToken: CancelToken(),
    );
    current = false;
    form.complete(FormData());
    await expectLater(upload, throwsA(isA<ChatMediaGatewayException>()));
    expect(api.posts, 0);
  });
  test(
    'session switch during async token acquisition cancels before dispatch',
    () async {
      final token = Completer<String?>();
      final entered = Completer<void>();
      bool current = true;
      int dispatched = 0;
      final dio = Dio();
      dio.interceptors.add(
        AuthInterceptor(
          accessTokenProvider: () {
            entered.complete();
            return token.future;
          },
        ),
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            dispatched++;
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: <String, dynamic>{
                  'asset': {'id': 7, 'status': 'ready'},
                },
              ),
            );
          },
        ),
      );
      final gateway = PlatformChatMediaGateway(
        apiClient: ApiClient(dio: dio),
        formBuilder:
            ({
              required mediaType,
              required filePath,
              required fileName,
              required metadata,
            }) async => FormData(),
      );
      final upload = gateway.uploadForSession(
        ChatAttachmentKind.image,
        const ChatPickedMedia(path: 'fixture', name: 'fixture.png'),
        isCurrent: () => current,
        cancelToken: CancelToken(),
      );
      await entered.future;
      current = false;
      token.complete('test-fixture-only');
      await expectLater(upload, throwsA(isA<ChatMediaGatewayException>()));
      expect(dispatched, 0);
    },
  );
  testWidgets(
    'upload completion after same ID relogin cannot send attachment',
    (tester) async {
      final api = _Api();
      final gateway = _Gateway();
      await _show(tester, api, gateway: gateway);
      api.pending.complete(const NetworkSuccess({'items': []}));
      await tester.pump();
      await tester.tap(find.byTooltip('发送图片'));
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LiveChatPage)),
      );
      (container.read(sessionProvider.notifier) as _Session).relogin();
      await tester.pump();
      gateway.uploaded.complete(
        const ChatMediaUploadResponse(
          assetId: 7,
          publicUrl: null,
          status: 'ready',
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(api.posts, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'attachment authorization failure clears whole message projection',
    (tester) async {
      final api = _Api();
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(requestOptions: options, statusCode: 403),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );
      await _show(tester, api, dio: dio);
      api.pending.complete(
        const NetworkSuccess({
          'items': [
            {
              'content': '附件已拒消息',
              'attachments': [
                {
                  'media_asset': {'id': 7, 'media_type': 'image'},
                },
              ],
            },
          ],
        }),
      );
      await tester.pumpAndSettle();
      expect(find.text('附件已拒消息'), findsNothing);
      expect(find.textContaining('当前无法读取消息或附件'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'delayed load cannot restore messages after send authorization rejection',
    (tester) async {
      final api = _Api();
      await _show(tester, api);
      await tester.enterText(find.byType(TextField), '拒绝发送');
      await tester.tap(find.text('发送'));
      await tester.pump();
      api.pending.complete(
        const NetworkSuccess({
          'items': [
            {'content': '拒绝前旧消息'},
          ],
        }),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('拒绝前旧消息'), findsNothing);
      expect(find.textContaining('发送未完成'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('same ID relogin invalidates old load identity', (tester) async {
    final api = _Api();
    await _show(tester, api);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LiveChatPage)),
    );
    (container.read(sessionProvider.notifier) as _Session).relogin();
    await tester.pump();
    api.pending.complete(
      const NetworkSuccess({
        'items': [
          {'content': '旧登录消息'},
        ],
      }),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('旧登录消息'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
