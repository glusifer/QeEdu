import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/app.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shows [child] on a phone screen of [size], with the app's theme and
/// translations.
Future<void> pumpOnPhone(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  Size size = const Size(360, 780),
  double textScale = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: locale,
        theme: QeTheme.lightTheme,
        localizationsDelegates: qeLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

/// Lets real database work finish between frames. Widget tests run on a fake
/// clock that never completes it on its own.
Future<void> settleDb(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Schedules nothing, and counts how often it was asked to.
class SilentNotifications implements NotificationEngine {
  int schedules = 0;

  @override
  Future<void> init(Future<void> Function(String) onDeepLink) async {}

  @override
  Future<void> scheduleAllEnabled() async => schedules++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Starts the real app on [db], without notifications. Call [closeApp] at the
/// end of the test.
Future<ProviderContainer> pumpWholeApp(
  WidgetTester tester,
  QeDatabase db, {
  Size size = const Size(400, 800),
  Clock clock = const SystemClock(),
  SilentNotifications? notifications,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(clock),
        notificationEngineProvider.overrideWithValue(
          notifications ?? SilentNotifications(),
        ),
      ],
      child: const QeApp(),
    ),
  );
  await settleDb(tester);
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

String currentPath(ProviderContainer container) => container
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

Future<void> closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
