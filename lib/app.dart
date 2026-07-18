import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';

import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';

/// The root widget of the qeEdu application.
class QeApp extends ConsumerStatefulWidget {
  const QeApp({super.key});

  @override
  ConsumerState<QeApp> createState() => _QeAppState();
}

class _QeAppState extends ConsumerState<QeApp> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: _onAppResumed,
      onPause: _onAppPaused,
      onHide: _onAppPaused,
    );
    // Initial catch-up on bootstrap
    _onAppResumed();
    
    // Defer notification init until first frame to safely access context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNotifications();
    });
  }

  Future<void> _initNotifications() async {
    final engine = ref.read(notificationEngineProvider);
    await engine.init((payload) async {
      // Deep link navigation
      if (mounted && payload.startsWith('qeedu://')) {
        final route = payload.replaceFirst('qeedu:/', '');
        ref.read(routerProvider).go(route);
      }
    });
    // Schedule initially
    await engine.scheduleAllEnabled();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  Future<void> _onAppResumed() async {
    final db = ref.read(dbProvider);
    const config = SrsConfig();
    final streakEngine = StreakEngine(db: db, config: config);
    await streakEngine.evaluateCatchup(DateTime.now());
    
    if (mounted) {
      final engine = ref.read(notificationEngineProvider);
      await engine.scheduleAllEnabled();
    }
  }

  Future<void> _onAppPaused() async {
    if (mounted) {
      final engine = ref.read(notificationEngineProvider);
      await engine.scheduleAllEnabled();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);

    return QeMotion(
      reduceMotion: reduceMotion,
      child: MaterialApp.router(
        title: 'qeEdu',
        debugShowCheckedModeBanner: false,
        theme: QeTheme.lightTheme,
        darkTheme: QeTheme.darkTheme,
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }
}
