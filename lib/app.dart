import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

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
    // Shared engine (settings-driven config, achievement hook) + Clock (NFR-1).
    final streakEngine = ref.read(streakEngineProvider);
    await streakEngine.evaluateCatchup(ref.read(clockProvider).now());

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
    await _runAutoBackupIfDue();
  }

  Future<void> _runAutoBackupIfDue() async {
    final settings = ref.read(settingsServiceProvider);
    final folder = settings.autoBackupFolder;
    final clock = ref.read(clockProvider);
    final db = ref.read(dbProvider);

    final lastAtRow = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals('backup_last_at'))).getSingleOrNull();
    final lastBackupAtMs = int.tryParse(lastAtRow?.value ?? '');

    final due = BackupService.isAutoBackupDue(
      enabled: settings.autoBackupEnabled,
      folder: folder,
      lastBackupAtMs: lastBackupAtMs,
      nowMs: clock.now().millisecondsSinceEpoch,
    );
    if (!due) return;

    try {
      final backupService = BackupService(db, clock);
      final zipPath = await backupService.createBackupArchive();
      await backupService.saveBackupToFolder(zipPath, folder!);
      await backupService.pruneOldest(folder, settings.autoBackupKeepN);
    } catch (_) {
      // Best-effort background task; do not disrupt app lifecycle on failure.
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
        title: 'QE Edu',
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: QeTheme.lightTheme,
        darkTheme: QeTheme.darkTheme,
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }
}
