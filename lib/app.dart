import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:qe_edu/features/backup/presentation/backup_providers.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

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
      // Always comes before onPause, which would only repeat the work.
      onHide: _onAppHidden,
    );
    final caughtUp = _catchUpStreak();

    // Defer notification init until first frame to safely access context
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initNotifications();
      try {
        await caughtUp;
      } finally {
        await _scheduleNotifications();
      }
      if (!mounted) return;
      await ref.read(mediaStoreProvider).collectGarbage(ref.read(dbProvider));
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
  }

  Future<void> _scheduleNotifications() async {
    if (!mounted) return;
    await ref.read(notificationEngineProvider).scheduleAllEnabled();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  /// Shared engine (settings-driven config, achievement hook) + Clock (NFR-1).
  Future<void> _catchUpStreak() => ref
      .read(streakEngineProvider)
      .evaluateCatchup(ref.read(clockProvider).now());

  Future<void> _onAppResumed() async {
    await _catchUpStreak();
    await _scheduleNotifications();
  }

  Future<void> _onAppHidden() async {
    await _scheduleNotifications();
    if (!mounted) return;
    // Switching apps back and forth must not start a second backup.
    await (_autoBackup ??= _runAutoBackupIfDue().whenComplete(
      () => _autoBackup = null,
    ));
  }

  Future<void>? _autoBackup;

  Future<void> _runAutoBackupIfDue() async {
    final settings = ref.read(settingsServiceProvider);
    final clock = ref.read(clockProvider);
    final db = ref.read(dbProvider);
    if (!settings.autoBackupEnabled) return;
    final folder =
        settings.autoBackupFolder ??
        await BackupService.defaultAutoBackupFolder(
          publicFolder: ref.read(publicBackupFolderProvider),
        );

    // Also between backups: earlier versions left the pictures unmarked.
    await BackupService.keepOutOfGallery(folder);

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

    // Records its own outcome for Settings to show (audit F-17).
    await BackupService(
      db,
      clock,
      media: ref.read(mediaStoreProvider),
    ).runAutoBackup(folder: folder, keepN: settings.autoBackupKeepN);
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
        localizationsDelegates: qeLocalizationsDelegates,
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
