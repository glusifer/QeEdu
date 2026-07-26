import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/app.dart';
import 'package:qe_edu/core/logging/qe_log.dart';
import 'package:qe_edu/core/presentation/fatal_error_screen.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:qe_edu/features/widget/presentation/qe_tray_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

void main() {
  // Plan §10.6 / §18.6: last-resort zone guard; no upload (SEC-1).
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        QeLog.error(
          'FlutterError: ${details.exceptionAsString()}',
          details.exception,
          details.stack,
        );
      };

      try {
        if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          await windowManager.ensureInitialized();
          const windowOptions = WindowOptions(
            size: Size(1100, 750),
            minimumSize: Size(800, 600),
            center: true,
            title: 'QE Edu',
          );
          unawaited(
            windowManager.waitUntilReadyToShow(windowOptions, () async {
              await windowManager.show();
              await windowManager.focus();
            }),
          );
        }

        await NotificationEngine.initializeTimezones();

        final prefs = await SharedPreferences.getInstance();
        await SettingsService(prefs).migrateIfNeeded();

        // F9-12: ProviderContainer for Windows tray service.
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );

        // F9-12: Initialize Windows system-tray badge (no-op on non-Windows).
        await QeTrayService.instance.init(container);

        runApp(
          UncontrolledProviderScope(
            container: container,
            child: const QeApp(),
          ),
        );
      } catch (error, stack) {
        QeLog.error('Bootstrap failure', error, stack);
        runApp(FatalErrorScreen(error: error, stackTrace: stack));
      }
    },
    (error, stack) {
      QeLog.error('Uncaught zone error', error, stack);
    },
  );
}
