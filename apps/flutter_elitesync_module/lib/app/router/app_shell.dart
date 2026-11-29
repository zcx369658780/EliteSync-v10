import 'package:flutter_elitesync_module/app/config/v2_product_build.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_elitesync_module/app/router/app_route_names.dart';
import 'package:flutter_elitesync_module/app/router/rtc_invite_coordinator.dart';
import 'package:flutter_elitesync_module/core/storage/cache_keys.dart';
import 'package:flutter_elitesync_module/design_system/components/bars/app_bottom_nav_bar.dart';
import 'package:flutter_elitesync_module/design_system/components/brand/floating_dock_bottom_bar.dart';
import 'package:flutter_elitesync_module/design_system/components/layout/ui_s3_canvas.dart';
import 'package:flutter_elitesync_module/features/discover/presentation/pages/discover_page.dart';
import 'package:flutter_elitesync_module/features/home/presentation/pages/home_page.dart';
import 'package:flutter_elitesync_module/features/match/presentation/pages/match_portal_page.dart';
import 'package:flutter_elitesync_module/features/me/presentation/pages/me_landing_page.dart';
import 'package:flutter_elitesync_module/features/onboarding/presentation/first_use_onboarding_page.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/pages/conversation_list_page.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/pages/live_conversation_list_page.dart';
import 'package:flutter_elitesync_module/features/notification/domain/entities/notification_item_entity.dart';
import 'package:flutter_elitesync_module/features/progress/presentation/pages/progress_page.dart';
import 'package:flutter_elitesync_module/features/rtc/domain/entities/rtc_session_entity.dart';
import 'package:flutter_elitesync_module/features/status/presentation/providers/status_posts_provider.dart';
import 'package:flutter_elitesync_module/features/chat/presentation/providers/chat_providers.dart';
import 'package:flutter_elitesync_module/features/home/presentation/providers/home_provider.dart';
import 'package:flutter_elitesync_module/features/match/presentation/providers/match_providers.dart';
import 'package:flutter_elitesync_module/shared/providers/navigation_guard_provider.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';

NotificationItemEntity? selectLatestRtcInvite(
  List<NotificationItemEntity> notifications,
) {
  for (final item in notifications) {
    if (!isRtcInviteNotification(item)) continue;
    return item;
  }
  return null;
}

bool isRtcInviteNotification(NotificationItemEntity item) {
  if (item.kind != 'rtc_call_invite' || item.isRead) return false;
  final callId =
      (item.routeArgs['call_id'] as num?)?.toInt() ??
      (item.payload['call_id'] as num?)?.toInt() ??
      0;
  if (callId <= 0) return false;
  final routeName = item.routeName.trim();
  if (routeName.isNotEmpty && routeName != 'rtc_call') {
    return false;
  }
  return true;
}

RtcSessionEntity? selectLatestIncomingRtcCall(
  List<RtcSessionEntity> calls,
  int currentUserId,
) {
  for (final call in calls) {
    if (call.peerUserId != currentUserId) continue;
    if (!call.isIncoming) continue;
    if (!['calling', 'ringing'].contains(call.status)) continue;
    if (call.isTerminal) continue;
    return call;
  }
  return null;
}

final appShellRtcInviteWatcherEnabledProvider = Provider<bool>(
  (ref) => ref.watch(appEnvProvider).useLiveKitRtc,
);

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const _progressIndex = 1;

  bool _warmed = false;

  @override
  void initState() {
    super.initState();
    // ignore: avoid_print
    print('APP_SHELL_INIT');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(appShellRtcInviteWatcherEnabledProvider)) {
        startRtcInviteWatcher(ref);
      }
      _warmupProviders();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _warmupProviders() async {
    if (ref.read(appEnvProvider).restorationLocalBuild) return;
    if (_warmed) return;
    _warmed = true;
    final lite =
        await ref
            .read(localStorageProvider)
            .getBool(CacheKeys.performanceLiteMode) ??
        false;
    if (lite) return;

    final initialRoute = (ref.read(appEnvProvider).initialRoute ?? '').trim();
    final targets = <Future<void>>[];

    void warm(Future<dynamic> future) {
      targets.add(future.then((_) {}));
    }

    // 只预热当前首进页相关 provider，避免一次性 warm 过多链路拉高启动负担。
    if (initialRoute.startsWith(AppRouteNames.messages)) {
      warm(ref.read(conversationListProvider.future));
    } else if (initialRoute.startsWith(AppRouteNames.progressMatch) ||
        initialRoute.startsWith(AppRouteNames.match)) {
      warm(ref.read(matchRoundProjectionProvider.future));
    } else if (initialRoute.startsWith(AppRouteNames.statusSquare)) {
      warm(ref.read(statusPostsProvider.future));
    } else {
      warm(ref.read(homeProvider.future));
    }

    try {
      await Future.wait(targets);
    } catch (_) {
      // warmup 失败不应阻塞主链路；页面本身仍会按各自 provider 兜底。
    }
  }

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ignore: avoid_print
    print('APP_SHELL_BUILD index=${widget.navigationShell.currentIndex}');
    const items = [
      AppBottomNavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: '首页',
      ),
      AppBottomNavItem(
        icon: Icons.route_outlined,
        activeIcon: Icons.route_rounded,
        label: '匹配',
      ),
      AppBottomNavItem(
        icon: Icons.chat_bubble_outline,
        activeIcon: Icons.chat_bubble,
        label: '消息',
      ),
      AppBottomNavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: '我的',
      ),
    ];
    return Scaffold(
      body: FirstUseOnboardingAutomaticEntry(
        storage: ref.read(localStorageProvider),
        eligible: !UiS3Design.enabled,
        child: widget.navigationShell,
      ),
      extendBody: !UiS3Design.enabled,
      bottomNavigationBar: UiS3Design.enabled
          ? AppBottomNavBar(
              currentIndex: widget.navigationShell.currentIndex,
              onTap: _onTap,
              items: items,
            )
          : FloatingDockBottomBar(
              currentIndex: widget.navigationShell.currentIndex,
              onTap: _onTap,
              browseMode: widget.navigationShell.currentIndex != _progressIndex,
              centerActionLabel: null,
              onCenterActionTap: null,
              items: items,
            ),
    );
  }
}

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(navigationGuardProvider);
    final env = ref.watch(appEnvProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      if (nav.isBootstrapLoading) return;

      if (!nav.isLoggedIn) {
        context.go(AppRouteNames.login);
        return;
      }

      // Resume an explicit entry after bootstrap. The router still applies
      // authentication and the target's own readiness/permission guards.
      final entry = env.initialRoute;
      if (entry != null &&
          ![
            AppRouteNames.splash,
            AppRouteNames.login,
            AppRouteNames.register,
          ].contains(entry)) {
        context.go(entry);
        return;
      }

      if (!V2ProductBuild.integratedNavigation && !nav.isReadinessEstablished) {
        context.go(AppRouteNames.meReadiness);
        return;
      }

      context.go(AppRouteNames.home);
    });

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF081221), Color(0xFF0C1B31), Color(0xFF122643)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(strokeWidth: 2.5),
              SizedBox(height: 12),
              Text('正在进入慢约会…', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeShellPage extends StatelessWidget {
  const HomeShellPage({super.key});

  @override
  Widget build(BuildContext context) => const HomePage();
}

class ProgressShellPage extends StatelessWidget {
  const ProgressShellPage({super.key});

  @override
  Widget build(BuildContext context) => const ProgressPage();
}

class MatchShellPage extends StatelessWidget {
  const MatchShellPage({super.key});

  @override
  Widget build(BuildContext context) => const MatchPortalPage();
}

class DiscoverShellPage extends StatelessWidget {
  const DiscoverShellPage({super.key});

  @override
  Widget build(BuildContext context) => const DiscoverPage();
}

class MessagesShellPage extends ConsumerWidget {
  const MessagesShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(appEnvProvider).restorationLocalBuild
      ? const LiveConversationListPage()
      : const ConversationListPage();
}

class MeShellPage extends ConsumerWidget {
  const MeShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MeLandingPage(
    restorationLocalBuild: ref.watch(appEnvProvider).restorationLocalBuild,
  );
}
