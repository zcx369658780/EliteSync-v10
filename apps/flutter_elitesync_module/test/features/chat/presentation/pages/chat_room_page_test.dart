import 'dart:async';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_elitesync_module/app/router/app_route_names.dart';
import 'package:flutter_elitesync_module/core/network/api_client.dart';
import 'package:flutter_elitesync_module/core/network/network_result.dart';
import 'package:flutter_elitesync_module/core/telemetry/app_telemetry_service.dart';
import 'package:flutter_elitesync_module/core/telemetry/frontend_telemetry.dart';
import 'package:flutter_elitesync_module/features/rtc/data/datasource/rtc_remote_data_source.dart';
import 'package:flutter_elitesync_module/features/rtc/domain/entities/rtc_session_entity.dart';
import 'package:flutter_elitesync_module/features/rtc/domain/services/rtc_permission_service.dart';
import 'package:flutter_elitesync_module/features/rtc/presentation/providers/rtc_providers.dart';
import 'package:flutter_elitesync_module/shared/enums/auth_status.dart';
import 'package:flutter_elitesync_module/shared/models/user_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_elitesync_module/core/storage/local_storage_service.dart';
import 'package:flutter_elitesync_module/core/storage/cache_keys.dart';
import 'package:flutter_elitesync_module/design_system/theme/app_theme.dart';
import 'package:flutter_elitesync_module/app/config/app_env.dart';
import 'package:flutter_elitesync_module/app/config/app_flavor.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/conversation_entity.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/chat_route_state.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/chat_send_attempt.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/chat_send_failure.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/message_entity.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/message_attachment_entity.dart';
import 'package:flutter_elitesync_module/features/chat/domain/entities/send_message_result.dart';
import 'package:flutter_elitesync_module/features/chat/data/gateway/chat_media_gateway.dart';
import 'package:flutter_elitesync_module/features/chat/domain/repository/chat_repository.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/pages/chat_room_page.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/providers/chat_providers.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/state/conversation_access_state.dart';
import 'package:flutter_elitesync_module/features/chat/domain/product_conversation_contract.dart';
import 'package:flutter_elitesync_module/features/connection/domain/product_connection_contract.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/widgets/message_input_bar.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';
import 'package:flutter_elitesync_module/shared/providers/session_provider.dart';

final _syntheticAuthorizedConversationAccess =
    ProductConversationAccessAdapter.resolve(
      connection: const ProductConnectionEvidence.authoritative(
        ProductConnectionState.active,
      ),
      messagingConsent: const MessagingConsentEvidence.authoritative(
        MessagingConsentState.mutual,
      ),
    );

class FakeLocalStorageService extends LocalStorageService {
  final Map<String, Object?> _values = <String, Object?>{};
  final List<String> stringReads = [];
  final List<String> stringWrites = [];
  final List<String> removals = [];

  void seedString(String key, String value) => _values[key] = value;
  String? storedString(String key) => _values[key] as String?;

  @override
  Future<String?> getString(String key) async {
    stringReads.add(key);
    final value = _values[key];
    return value is String ? value : null;
  }

  @override
  Future<bool> setString(String key, String value) async {
    stringWrites.add(key);
    _values[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    removals.add(key);
    _values.remove(key);
    return true;
  }
}

class FakeChatRepository implements ChatRepository {
  Completer<List<MessageEntity>>? pendingMessages;
  int sendMessageCount = 0;
  String? lastSentText;
  List<int>? lastAttachmentIds;
  List<MessageEntity> messages = const [];
  bool failMessages = false;
  bool failSend = false;
  String? echoedClientIdOverride;
  Object? nextSendFailure;
  final List<String?> sentClientMessageIds = <String?>[];

  @override
  Future<List<ConversationEntity>> getConversations() async => const [];

  @override
  Future<ConversationEntity> getConversation(int conversationId) async =>
      ConversationEntity(
        id: '23',
        name: 'Stored Peer',
        lastMessage: '',
        lastTime: '',
        unread: 0,
        conversationId: conversationId,
        peerUserId: 23,
      );

  @override
  Future<List<MessageEntity>> getMessages(String conversationId) async {
    if (pendingMessages != null) return pendingMessages!.future;
    if (failMessages) throw Exception('network unavailable');
    return messages;
  }

  @override
  Stream<MessageEntity> observeMessages(String conversationId) =>
      const Stream<MessageEntity>.empty();

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    String text, {
    List<int> attachmentIds = const [],
    String? clientMessageId,
  }) async {
    sendMessageCount += 1;
    lastSentText = text;
    lastAttachmentIds = List<int>.of(attachmentIds);
    sentClientMessageIds.add(clientMessageId);
    final nextFailure = nextSendFailure;
    nextSendFailure = null;
    if (nextFailure != null) throw nextFailure;
    if (failSend) throw StateError('raw send failure detail');
    return SendMessageResult(
      serverMessageId: 1,
      conversationId: 1,
      clientMessageId: echoedClientIdOverride ?? clientMessageId,
      idempotentReplay: false,
      message: MessageEntity(
        id: '1',
        mine: true,
        text: text,
        time: '2026-08-03T00:00:00Z',
        attachments: const [],
        clientMessageId: clientMessageId,
      ),
    );
  }
}

class FakeChatMediaGateway implements ChatMediaGateway {
  ChatPickedMedia? picked = const ChatPickedMedia(
    path: r'D:\G1P2_FAKE_ONLY\synthetic.png',
    name: 'synthetic.png',
  );
  Object? pickError;
  ChatMediaUploadResponse response = const ChatMediaUploadResponse(
    assetId: 42,
    publicUrl: 'https://example.invalid/synthetic.png',
    status: 'ready',
  );
  Object? uploadError;
  int pickCount = 0;
  int uploadCount = 0;

  @override
  Future<ChatPickedMedia?> pick(ChatAttachmentKind kind) async {
    pickCount += 1;
    if (pickError != null) throw pickError!;
    return picked;
  }

  @override
  Future<ChatMediaUploadResponse> upload(
    ChatAttachmentKind kind,
    ChatPickedMedia media,
  ) async {
    uploadCount += 1;
    if (uploadError != null) throw uploadError!;
    return response;
  }
}

class RecordingAttachmentTelemetry implements ChatAttachmentTelemetry {
  final List<String> events = <String>[];

  @override
  void pickerOpened(ChatAttachmentKind kind) {
    events.add('${kind.mediaType}:picker');
  }

  @override
  void uploadStarted(ChatAttachmentKind kind) {
    events.add('${kind.mediaType}:started');
  }

  @override
  void uploadSucceeded(ChatAttachmentKind kind, int assetId) {
    events.add('${kind.mediaType}:success:$assetId');
  }

  @override
  void uploadFailed(ChatAttachmentKind kind, String errorCode) {
    events.add('${kind.mediaType}:failed:$errorCode');
  }
}

Widget _chatMediaApp({
  required FakeChatRepository repository,
  required FakeChatMediaGateway gateway,
  required RecordingAttachmentTelemetry telemetry,
}) {
  return ProviderScope(
    overrides: [
      conversationAccessProvider.overrideWithBuild((ref, notifier) =>
        _syntheticAuthorizedConversationAccess,
      ),
      appEnvProvider.overrideWithValue(
        const AppEnv(
          flavor: AppFlavor.dev,
          appName: 'EliteSync',
          apiBaseUrl: 'http://localhost',
          useMockData: false,
          useMockChat: false,
        ),
      ),
      localStorageProvider.overrideWithValue(FakeLocalStorageService()),
      chatRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: ChatRoomPage(
        routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '合成测试用户'),
        mediaGateway: gateway,
        attachmentTelemetry: telemetry,
      ),
    ),
  );
}

class _CallSession extends SessionNotifier {
  @override
  SessionState build() => const SessionState(
    status: AuthStatus.authenticated,
    user: UserSummary(id: 1, phone: 'fictional'),
    accessToken: 'fictional-call-session',
  );
}

class _CallPermissions implements RtcPermissionService {
  _CallPermissions({this.failCheck = false, this.granted = true});
  bool failCheck;
  bool granted;
  @override
  Future<bool> hasVoiceCallPermission() async {
    if (failCheck) {
      failCheck = false;
      throw StateError('fictional permission check unavailable');
    }
    return granted;
  }
  @override
  Future<bool> hasCameraPermission() async => true;
  @override
  Future<bool> ensureCameraPermission() async => true;
  @override
  Future<bool> ensureVoiceCallPermission() async => true;
  @override
  Future<bool> openSettings() async => true;
}

class _CallSource extends RtcRemoteDataSource {
  _CallSource({this.alwaysDenied = false, this.failFirst = true})
      : super(apiClient: ApiClient(dio: Dio()));
  final bool alwaysDenied;
  final bool failFirst;
  final modes = <String>[];
  @override
  Future<RtcSessionEntity> createCall({
    required int peerUserId,
    String mode = 'voice',
  }) async {
    modes.add(mode);
    if (alwaysDenied || (failFirst && modes.length == 1)) {
      throw StateError('fictional permission error');
    }
    return RtcSessionEntity.fromJson({
      'id': 17,
      'mode': mode,
      'status': 'calling',
      'is_terminal': false,
      'is_initiator': true,
    });
  }
}

class _CallTelemetry extends AppTelemetryService {
  _CallTelemetry()
      : super(apiClient: ApiClient(dio: Dio()), appVersionProvider: () async => 'test');
  @override
  Future<NetworkResult<Map<String, dynamic>>> postEvent(
    String path, {
    required String sourcePage,
    Object? body,
  }) async => const NetworkSuccess({});
}

Widget _callChatApp(
  _CallSource source,
  List<String> permissionVisits, {
  RtcPermissionService? permissions,
  FakeChatRepository? repository,
}) {
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => ChatRoomPage(
        routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '虚构通话用户'),
      ),
    ),
    GoRoute(
      path: AppRouteNames.rtcPermission,
      builder: (context, state) {
        permissionVisits.add(state.uri.path);
        return Scaffold(body: TextButton(
          onPressed: () => context.pop(true),
          child: const Text('测试确认权限'),
        ));
      },
    ),
    GoRoute(
      path: '${AppRouteNames.rtcCall}/:callId',
      builder: (_, _) => const Scaffold(body: Text('fake-call-room')),
    ),
  ]);
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [
      conversationAccessProvider.overrideWithBuild((ref, notifier) =>
        _syntheticAuthorizedConversationAccess,
      ),
      sessionProvider.overrideWith(_CallSession.new),
      localStorageProvider.overrideWithValue(FakeLocalStorageService()),
      chatRepositoryProvider.overrideWithValue(repository ?? FakeChatRepository()),
      rtcRemoteDataSourceProvider.overrideWithValue(source),
      rtcPermissionServiceProvider.overrideWithValue(permissions ?? _CallPermissions()),
      frontendTelemetryProvider.overrideWithValue(FrontendTelemetry(telemetry: _CallTelemetry())),
    ],
    child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  );
}

Widget _basicChatApp(FakeChatRepository repository) => ProviderScope(
  overrides: [
    conversationAccessProvider.overrideWithBuild((ref, notifier) =>
      _syntheticAuthorizedConversationAccess,
    ),
    appEnvProvider.overrideWithValue(
      const AppEnv(
        flavor: AppFlavor.dev,
        appName: 'EliteSync',
        apiBaseUrl: 'http://localhost',
        useMockData: false,
        useMockChat: false,
      ),
    ),
    localStorageProvider.overrideWithValue(FakeLocalStorageService()),
    chatRepositoryProvider.overrideWithValue(repository),
  ],
  child: MaterialApp(
    theme: AppTheme.light,
    home: ChatRoomPage(
      routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '重试测试用户'),
    ),
  ),
);

Future<void> _pickSyntheticImage(WidgetTester tester) async {
  await tester.tap(find.byTooltip('添加图片或视频'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('选择图片'));
  await tester.pumpAndSettle();
}

Future<void> _pickSyntheticVideo(WidgetTester tester) async {
  await tester.tap(find.byTooltip('添加图片或视频'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('选择视频'));
  await tester.pumpAndSettle();
}

Future<void> _showSyntheticAttachmentCard(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('synthetic.png'),
    260,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> _confirmManualSend(WidgetTester tester) async {
  tester.widget<MessageInputBar>(find.byType(MessageInputBar)).onSend();
  await tester.pumpAndSettle();
}

const _productionScope = bool.fromEnvironment('ELITESYNC_V2_PRODUCTION_RELEASE');

void main() {
  testWidgets(
    'Production legacy chat exposes messaging without RTC controls',
    (tester) async {
      final source = _CallSource();
      final permissionVisits = <String>[];
      await tester.pumpWidget(_callChatApp(source, permissionVisits));
      await tester.pumpAndSettle();
      expect(find.byTooltip('语音通话'), findsNothing);
      expect(find.byTooltip('视频通话'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(source.modes, isEmpty);
      expect(permissionVisits, isEmpty);
    },
    skip: !_productionScope,
  );
  testWidgets(
    'permission return waits for the same foreground authorization read',
    (tester) async {
      final source = _CallSource(failFirst: false);
      final permissions = _CallPermissions(granted: false);
      final repository = FakeChatRepository();
      await tester.pumpWidget(
        _callChatApp(
          source,
          [],
          permissions: permissions,
          repository: repository,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('视频通话'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('现在视频'));
      await tester.pumpAndSettle();
      expect(source.modes, isEmpty);
      repository.pendingMessages = Completer<List<MessageEntity>>();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      permissions.granted = true;
      await tester.tap(find.text('测试确认权限'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(source.modes, isEmpty);
      repository.pendingMessages!.complete(const []);
      await tester.pumpAndSettle();
      expect(source.modes, ['video']);
      expect(find.text('fake-call-room'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Home during permission return cancels the pending call intent', (
    tester,
  ) async {
    final source = _CallSource(failFirst: false);
    final permissions = _CallPermissions(granted: false);
    final repository = FakeChatRepository();
    await tester.pumpWidget(
      _callChatApp(
        source,
        [],
        permissions: permissions,
        repository: repository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('视频通话'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现在视频'));
    await tester.pumpAndSettle();
    repository.pendingMessages = Completer<List<MessageEntity>>();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    permissions.granted = true;
    await tester.tap(find.text('测试确认权限'));
    await tester.pump();
    repository.pendingMessages!.complete(const []);
    await tester.pumpAndSettle();
    expect(source.modes, isEmpty);
    expect(find.text('fake-call-room'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('video permission retry preserves video without a second invitation confirmation', (tester) async {
    final source = _CallSource();
    final permissionVisits = <String>[];
    await tester.pumpWidget(_callChatApp(source, permissionVisits));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('视频通话'));
    await tester.pumpAndSettle();
    expect(find.text('视频前先确认节奏'), findsOneWidget);
    await tester.tap(find.text('现在视频'));
    await tester.pumpAndSettle();
    expect(source.modes, ['video']);
    await tester.tap(find.text('测试确认权限'));
    await tester.pumpAndSettle();
    expect(source.modes, ['video', 'video']);
    expect(permissionVisits, [AppRouteNames.rtcPermission]);
    expect(find.text('fake-call-room'), findsOneWidget);
    expect(find.text('语音前先确认节奏'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('repeated permission failure stops once and makes call controls usable again', (tester) async {
    final source = _CallSource(alwaysDenied: true);
    final permissionVisits = <String>[];
    await tester.pumpWidget(_callChatApp(source, permissionVisits));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('视频通话'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现在视频'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试确认权限'));
    await tester.pumpAndSettle();
    expect(source.modes, ['video', 'video']);
    expect(permissionVisits, [AppRouteNames.rtcPermission]);
    expect(find.text('暂时无法开始视频通话，请稍后重试'), findsOneWidget);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.videocam_outlined)).onPressed, isNotNull);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.call_outlined)).onPressed, isNotNull);
    await tester.tap(find.byTooltip('视频通话'));
    await tester.pumpAndSettle();
    expect(find.text('视频前先确认节奏'), findsOneWidget);
    await tester.tap(find.text('继续文字'));
    await tester.pumpAndSettle();
    expect(source.modes, ['video', 'video']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('permission check exception reports failure and releases call controls', (tester) async {
    final source = _CallSource();
    await tester.pumpWidget(_callChatApp(source, [], permissions: _CallPermissions(failCheck: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('视频通话'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现在视频'));
    await tester.pumpAndSettle();
    expect(find.text('暂时无法开始视频通话，请稍后重试'), findsOneWidget);
    expect(source.modes, isEmpty);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.videocam_outlined)).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('视频通话'));
    await tester.pumpAndSettle();
    expect(find.text('视频前先确认节奏'), findsOneWidget);
    await tester.tap(find.text('继续文字'));
    await tester.pumpAndSettle();
    expect(source.modes, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  test('ChatSendAttempt creates canonical UUID-v4 and immutable payload', () {
    final attempt = ChatSendAttempt.create(
      peerUserId: 2,
      content: 'trimmed',
      attachmentIds: [7, 2, 7],
    );

    expect(
      attempt.clientMessageId,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(attempt.localMessageId, 'local-${attempt.clientMessageId}');
    expect(attempt.attachmentIds, [7, 2, 7]);
    expect(() => attempt.attachmentIds.add(9), throwsUnsupportedError);
  });

  test('ChatSendAttempt payload equality preserves order and trimmed text', () {
    final attempt = ChatSendAttempt(
      clientMessageId: '00000000-0000-4000-8000-000000000001',
      peerUserId: 2,
      content: 'same',
      attachmentIds: [4, 8],
    );

    expect(
      attempt.hasSamePayload(
        peerUserId: 2,
        content: ' same ',
        attachmentIds: [4, 8],
      ),
      isTrue,
    );
    expect(
      attempt.hasSamePayload(
        peerUserId: 2,
        content: 'same',
        attachmentIds: [8, 4],
      ),
      isFalse,
    );
  });

  testWidgets('mismatched acknowledgement stays unknown and retains logical key', (tester) async {
    final repository = FakeChatRepository()..echoedClientIdOverride = 'unrelated-response';
    await tester.pumpWidget(_basicChatApp(repository));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'same synthetic payload');
    await _confirmManualSend(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, 'same synthetic payload');
    expect(find.textContaining('发送结果尚未确认'), findsOneWidget);
    repository.echoedClientIdOverride = null;
    await _confirmManualSend(tester);
    expect(repository.sentClientMessageIds, hasLength(2));
    expect(repository.sentClientMessageIds[1], repository.sentClientMessageIds[0]);
  });

  testWidgets('unchanged explicit retry reuses the exact client key', (
    tester,
  ) async {
    final repository = FakeChatRepository()
      ..nextSendFailure = StateError('first attempt failed');
    await tester.pumpWidget(_basicChatApp(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'same payload');
    await _confirmManualSend(tester);
    await tester.pumpAndSettle();
    expect(find.text('这条消息尚未确认发送，输入已保留。'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('这条消息尚未确认发送，输入已保留。'), findsOneWidget);
    await tester.tap(find.text('重试发送'));
    await tester.pumpAndSettle();

    expect(find.text('重试发送'), findsNothing);
    expect(find.text('这条消息尚未确认发送，输入已保留。'), findsNothing);
    expect(repository.sentClientMessageIds, hasLength(2));
    expect(
      repository.sentClientMessageIds[1],
      repository.sentClientMessageIds[0],
    );
  });

  testWidgets('changed payload creates a new client key', (tester) async {
    final repository = FakeChatRepository()
      ..nextSendFailure = StateError('first attempt failed');
    await tester.pumpWidget(_basicChatApp(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'first payload');
    await _confirmManualSend(tester);
    await tester.pumpAndSettle();
    expect(find.text('重试发送'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'changed payload');
    await tester.pump();
    expect(find.text('重试发送'), findsNothing);
    expect(find.text('输入已修改，可发送为新消息。'), findsOneWidget);
    await _confirmManualSend(tester);
    await tester.pumpAndSettle();

    expect(repository.sentClientMessageIds, hasLength(2));
    expect(
      repository.sentClientMessageIds[1],
      isNot(repository.sentClientMessageIds[0]),
    );
  });

  testWidgets('payload mismatch blocks unchanged same-key retry', (
    tester,
  ) async {
    final repository = FakeChatRepository()
      ..nextSendFailure = const ChatSendFailure(
        message: 'payload mismatch',
        statusCode: 409,
        serverCode: ChatSendFailure.payloadMismatchCode,
      );
    await tester.pumpWidget(_basicChatApp(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'conflicting payload');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(repository.sendMessageCount, 1);
    expect(find.textContaining('原发送请求冲突'), findsOneWidget);
  });

  testWidgets('ChatRoomPage hides engineering test messages', (tester) async {
    final repository = FakeChatRepository()
      ..messages = const [
        MessageEntity(
          id: 'm-engineering',
          mine: true,
          text: 'codex test message after fix',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-333',
          mine: true,
          text: '333',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-444',
          mine: true,
          text: '444',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-222',
          mine: true,
          text: '222',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-new-message-test',
          mine: true,
          text: '新消息测试',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-234',
          mine: true,
          text: '234',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-556',
          mine: true,
          text: '556',
          time: '10:00',
          attachments: <MessageAttachmentEntity>[],
        ),
        MessageEntity(
          id: 'm-user',
          mine: false,
          text: '我也喜欢慢节奏散步。',
          time: '10:01',
          attachments: <MessageAttachmentEntity>[],
        ),
      ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          appEnvProvider.overrideWithValue(
            const AppEnv(
              flavor: AppFlavor.dev,
              appName: 'EliteSync',
              apiBaseUrl: 'http://localhost',
              useMockData: true,
              useMockChat: true,
            ),
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '九紫瑶瑶'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('codex test message after fix'), findsNothing);
    expect(find.text('333'), findsNothing);
    expect(find.text('444'), findsNothing);
    expect(find.text('222'), findsNothing);
    expect(find.text('新消息测试'), findsNothing);
    expect(find.text('234'), findsNothing);
    expect(find.text('556'), findsNothing);
    expect(find.text('我也喜欢慢节奏散步。'), findsOneWidget);
  });

  testWidgets('ChatRoomPage neutralizes SmokeUser in visible header', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(
              peerUserId: 2,
              title: 'SmokeUser',
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('示例用户'), findsOneWidget);
    expect(find.text('SmokeUser'), findsNothing);
  });

  testWidgets('ChatRoomPage renders voice rhythm guidance for valid chat', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '九紫瑶瑶'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('语音节奏'), findsOneWidget);
    expect(find.text('本轮慢约会对话'), findsOneWidget);
    expect(find.textContaining('这段对话来自你已经确认的慢约会'), findsOneWidget);
    expect(find.text('查看语音前提示'), findsOneWidget);
    expect(find.text('今天适合怎样表达'), findsOneWidget);
    expect(find.text('从哪里开始'), findsOneWidget);
    expect(find.text('手动确认'), findsOneWidget);

    await tester.tap(find.text('查看语音前提示'));
    await tester.pumpAndSettle();

    expect(find.text('语音前先确认节奏'), findsOneWidget);
    expect(find.text('继续文字'), findsOneWidget);
    expect(find.text('现在语音'), findsOneWidget);

    await tester.tap(find.text('继续文字'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('关系节奏提示'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('关系节奏提示'), findsOneWidget);
    expect(find.textContaining('仍需你手动确认发送'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('冷场恢复建议'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('冷场恢复建议'), findsOneWidget);
    expect(find.textContaining('不会读取私密聊天'), findsOneWidget);
  });

  testWidgets('ChatRoomPage renders 5.9 low-pressure opening contract', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '九紫瑶瑶'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('低压开场建议'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('低压开场建议'), findsOneWidget);
    expect(find.textContaining('这只是开场建议，不会自动发出'), findsOneWidget);
    expect(find.text('从共同点开始'), findsOneWidget);
    expect(find.text('换个更自然的说法'), findsOneWidget);
    expect(find.text('低压问候建议'), findsOneWidget);
    expect(find.text('不要太急'), findsOneWidget);
    expect(find.text('可编辑草稿'), findsOneWidget);
    expect(find.text('冷场恢复'), findsOneWidget);
    expect(find.text('续话提示'), findsOneWidget);
    expect(find.text('填入后仍需你自己确认发送'), findsOneWidget);
    expect(find.textContaining('不会读取私密聊天'), findsOneWidget);
    expect(find.textContaining('不会写入资料'), findsOneWidget);
    expect(find.textContaining('不会自动发送消息'), findsOneWidget);
    expect(find.textContaining('自己确认是否发送'), findsOneWidget);
    expect(find.byTooltip('添加图片或视频'), findsOneWidget);

    await tester.tap(find.byTooltip('添加图片或视频'));
    await tester.pumpAndSettle();

    expect(find.text('选择图片'), findsOneWidget);
    expect(find.text('选择视频'), findsOneWidget);
  });

  testWidgets('ChatRoomPage ignores legacy draft and keeps current input local', (
    tester,
  ) async {
    final storage = FakeLocalStorageService();
    final repository = FakeChatRepository();
    final route = ChatRouteState.legacyPeer(peerUserId: 2, title: 'Synthetic Peer');
    final draftKey = '${CacheKeys.chatDraftPrefix}${route.stableKey}';
    storage.seedString(draftKey, 'OLD PRIVATE DRAFT');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(storage),
          chatRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: ChatRoomPage(routeState: route),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, isEmpty);
    expect(find.text('OLD PRIVATE DRAFT'), findsNothing);
    expect(storage.stringReads, isNot(contains(draftKey)));

    await tester.enterText(find.byType(TextField), 'current page input');
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, 'current page input');
    expect(storage.storedString(draftKey), 'OLD PRIVATE DRAFT');
    expect(storage.stringWrites, isNot(contains(draftKey)));
    expect(storage.removals, isNot(contains(draftKey)));
    expect(repository.sendMessageCount, 0);
  });

  testWidgets('ChatRoomPage opening suggestions fill input without sending', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '九紫瑶瑶'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    const drafts = <String, String>{
      '从共同点开始': '我看到我们有些相近的地方，想从一个轻松的问题开始：你最近最愿意投入的一件事是什么？',
      '换个更自然的说法': '刚刚那句话我想换个轻松点的问法：你平时更喜欢怎么慢慢认识一个人？',
      '低压问候建议': '嗨，今天过得怎么样？不用急着回，我只是想先从一个轻松的问候开始。',
      '不要太急': '我不想聊得太急。我们可以先从最近让你放松的一件小事聊起。',
    };

    for (final entry in drafts.entries) {
      await tester.scrollUntilVisible(
        find.text(entry.key),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();

      final input = tester.widget<TextField>(find.byType(TextField));
      expect(input.controller?.text, entry.value);
      expect(repository.sendMessageCount, 0);
      expect(repository.lastSentText, isNull);
    }
  });

  testWidgets('ChatRoomPage explains empty chat lifecycle state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '九紫瑶瑶'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('还没有消息'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('还没有消息'), findsOneWidget);
    expect(find.textContaining('这段对话来自本轮慢约会'), findsOneWidget);
    expect(find.textContaining('编辑好后再决定是否发送'), findsOneWidget);
    expect(find.text('返回会话列表'), findsOneWidget);
  });

  testWidgets('ChatRoomPage explains recoverable message loading failure', (
    tester,
  ) async {
    final repository = FakeChatRepository()..failMessages = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationAccessProvider.overrideWithBuild((ref, notifier) =>
            _syntheticAuthorizedConversationAccess,
          ),
          localStorageProvider.overrideWithValue(FakeLocalStorageService()),
          chatRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          home: ChatRoomPage(
            routeState: ChatRouteState.legacyPeer(peerUserId: 2, title: '九紫瑶瑶'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('消息加载失败'), findsOneWidget);
    expect(find.textContaining('暂时无法加载消息'), findsOneWidget);
    expect(find.textContaining('当前网络不稳定'), findsNothing);
    expect(find.textContaining('继续编辑草稿'), findsOneWidget);
    expect(find.text('返回会话列表'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets(
    'ChatRoomPage rolls back failed text send and restores a sanitized draft',
    (tester) async {
      final repository = FakeChatRepository()..failSend = true;
      final storage = FakeLocalStorageService();
      final route = ChatRouteState.legacyPeer(
        peerUserId: 2,
        title: '九紫瑶瑶',
      );
      final draftKey = '${CacheKeys.chatDraftPrefix}${route.stableKey}';
      storage.seedString(draftKey, 'OLD PRIVATE DRAFT');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            conversationAccessProvider.overrideWithBuild((ref, notifier) =>
              _syntheticAuthorizedConversationAccess,
            ),
            localStorageProvider.overrideWithValue(storage),
            chatRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.light,
            home: ChatRoomPage(routeState: route),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const draft = '这条消息发送失败后应保留';
      await tester.enterText(find.byType(TextField), draft);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(repository.sendMessageCount, 1);
      expect(repository.lastSentText, draft);
      expect(repository.lastAttachmentIds, isEmpty);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        draft,
      );
      expect(
        find.descendant(
          of: find.byType(MessageBubble),
          matching: find.text(draft),
        ),
        findsNothing,
      );
      expect(find.text('发送结果尚未确认；输入已保留，重试会使用同一个消息编号'), findsOneWidget);
      expect(find.textContaining('raw send failure detail'), findsNothing);
      expect(find.textContaining('发送成功'), findsNothing);
      expect(storage.storedString(draftKey), 'OLD PRIVATE DRAFT');
      expect(storage.stringWrites, isNot(contains(draftKey)));
      expect(storage.removals, isNot(contains(draftKey)));
    },
  );

  test('attachment response contract is finite and fail closed', () {
    ChatMediaResponseContract contract(String? status, {int? id, String? url}) {
      return ChatMediaResponseContract.evaluate(
        ChatMediaUploadResponse(assetId: id, publicUrl: url, status: status),
      );
    }

    for (final status in ['pending', 'uploading', 'processing']) {
      expect(
        contract(status).disposition,
        ChatMediaResponseDisposition.processing,
      );
    }
    for (final status in [
      null,
      '',
      'failed',
      'blocked',
      'deleted',
      'mystery',
    ]) {
      expect(contract(status).disposition, ChatMediaResponseDisposition.failed);
    }
    expect(
      contract(
        'ready',
        id: 42,
        url: 'https://example.invalid/fake.png',
      ).disposition,
      ChatMediaResponseDisposition.ready,
    );
    expect(
      contract(
        'uploaded',
        id: 42,
        url: 'https://example.invalid/fake.png',
      ).disposition,
      ChatMediaResponseDisposition.ready,
    );
    expect(
      contract('ready', id: null, url: null).errorCode,
      'invalid_response',
    );
  });

  testWidgets('attachment picker cancel selects nothing and does not fail', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway()..picked = null;
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticImage(tester);

    expect(gateway.pickCount, 1);
    expect(gateway.uploadCount, 0);
    expect(find.text('synthetic.png'), findsNothing);
    expect(telemetry.events, ['image:picker']);
  });

  testWidgets('attachment picker throw is sanitized and never uploads', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway()
      ..pickError = StateError('raw picker path and permission detail');
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticImage(tester);

    expect(gateway.uploadCount, 0);
    expect(find.text('图片选择失败，请重新选择'), findsOneWidget);
    expect(find.textContaining('raw picker'), findsNothing);
    expect(telemetry.events, ['image:picker', 'image:failed:picker_error']);
    expect(
      telemetry.events.where((event) => event.contains(':success:')),
      isEmpty,
    );
  });

  testWidgets('attachment upload throw is failed and not send ready', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway()
      ..uploadError = StateError('raw object storage failure');
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticImage(tester);
    await _showSyntheticAttachmentCard(tester);

    expect(find.text('上传失败'), findsOneWidget);
    expect(find.text('图片上传失败，请重新选择。'), findsOneWidget);
    expect(find.textContaining('object storage'), findsNothing);
    expect(telemetry.events, [
      'image:picker',
      'image:started',
      'image:failed:upload_failed',
    ]);
    expect(
      telemetry.events.where((event) => event.contains(':success:')),
      isEmpty,
    );
  });

  testWidgets('explicit failed metadata is quarantined from manual send', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway()
      ..response = const ChatMediaUploadResponse(
        assetId: 999,
        publicUrl: 'https://example.invalid/must-not-send.png',
        status: 'failed',
      );
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticImage(tester);
    await _showSyntheticAttachmentCard(tester);
    await tester.enterText(find.byType(TextField), '仅发送合成文本');
    await _confirmManualSend(tester);

    expect(repository.sendMessageCount, 1);
    expect(repository.lastSentText, '仅发送合成文本');
    expect(repository.lastAttachmentIds, isEmpty);
    expect(find.text('可以发送'), findsNothing);
    expect(find.text('重新选择'), findsOneWidget);
    expect(find.text('重试上传'), findsNothing);
    expect(telemetry.events, [
      'image:picker',
      'image:started',
      'image:failed:failed_status',
    ]);
    expect(
      telemetry.events.where((event) => event.contains(':success:')),
      isEmpty,
    );
  });

  testWidgets('processing attachment remains visible but non-send-ready', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway()
      ..response = const ChatMediaUploadResponse(
        assetId: 77,
        publicUrl: 'https://example.invalid/processing.png',
        status: 'processing',
      );
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticImage(tester);
    await _showSyntheticAttachmentCard(tester);
    expect(find.text('正在处理'), findsOneWidget);
    expect(find.text('图片正在处理，完成前不能发送。'), findsOneWidget);
    expect(telemetry.events, ['image:picker', 'image:started']);

    await tester.enterText(find.byType(TextField), '处理期间只发文本');
    await _confirmManualSend(tester);
    expect(repository.lastAttachmentIds, isEmpty);
  });

  testWidgets('known ready fake stays manual and sends only after tap', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway();
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticImage(tester);
    await _showSyntheticAttachmentCard(tester);
    expect(find.text('可以发送'), findsOneWidget);
    expect(repository.sendMessageCount, 0);
    expect(telemetry.events, [
      'image:picker',
      'image:started',
      'image:success:42',
    ]);

    await tester.enterText(find.byType(TextField), '合成文本与附件');
    await _confirmManualSend(tester);
    expect(repository.sendMessageCount, 1);
    expect(repository.lastAttachmentIds, [42]);
  });

  testWidgets(
    'video upload failure stays non-ready without success telemetry',
    (tester) async {
      final repository = FakeChatRepository();
      final gateway = FakeChatMediaGateway()
        ..picked = const ChatPickedMedia(
          path: r'D:\G1P2_FAKE_ONLY\synthetic.mp4',
          name: 'synthetic.mp4',
        )
        ..response = const ChatMediaUploadResponse(
          assetId: 88,
          publicUrl: 'https://example.invalid/must-not-send.mp4',
          status: 'failed',
        );
      final telemetry = RecordingAttachmentTelemetry();
      await tester.pumpWidget(
        _chatMediaApp(
          repository: repository,
          gateway: gateway,
          telemetry: telemetry,
        ),
      );
      await tester.pumpAndSettle();

      await _pickSyntheticVideo(tester);
      await tester.scrollUntilVisible(
        find.text('synthetic.mp4'),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('上传失败'), findsOneWidget);
      expect(find.text('可以发送'), findsNothing);
      expect(telemetry.events, [
        'video:picker',
        'video:started',
        'video:failed:failed_status',
      ]);
      expect(
        telemetry.events.where((event) => event.contains(':success:')),
        isEmpty,
      );
    },
  );

  testWidgets('known ready video remains manual until text send', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    final gateway = FakeChatMediaGateway()
      ..picked = const ChatPickedMedia(
        path: r'D:\G1P2_FAKE_ONLY\synthetic.mp4',
        name: 'synthetic.mp4',
      )
      ..response = const ChatMediaUploadResponse(
        assetId: 88,
        publicUrl: 'https://example.invalid/synthetic.mp4',
        status: 'ready',
      );
    final telemetry = RecordingAttachmentTelemetry();
    await tester.pumpWidget(
      _chatMediaApp(
        repository: repository,
        gateway: gateway,
        telemetry: telemetry,
      ),
    );
    await tester.pumpAndSettle();

    await _pickSyntheticVideo(tester);
    await tester.scrollUntilVisible(
      find.text('synthetic.mp4'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('可以发送'), findsOneWidget);
    expect(repository.sendMessageCount, 0);
    expect(telemetry.events, [
      'video:picker',
      'video:started',
      'video:success:88',
    ]);

    await tester.enterText(find.byType(TextField), '合成视频与文本');
    await _confirmManualSend(tester);
    expect(repository.sendMessageCount, 1);
    expect(repository.lastAttachmentIds, [88]);
  });
}
