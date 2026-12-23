import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/app.dart';
import 'package:qe_edu/core/logging/qe_log.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';
import 'package:qe_edu/core/presentation/fatal_error_screen.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        final prefs = await SharedPreferences.getInstance();
        await SettingsService(prefs).migrateIfNeeded();

        runApp(
          AppRestartScope(
            createContainer: () => ProviderContainer(
              overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            ),
            child: const QeApp(),
          ),
        );

        // Background initializations post-first frame
        unawaited(NotificationEngine.initializeTimezones());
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
