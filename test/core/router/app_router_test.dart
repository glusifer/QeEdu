import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/app.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/import/presentation/import_wizard_screen.dart';
import 'package:qe_edu/features/learning/presentation/session_screen.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockNotificationEngine implements NotificationEngine {
  @override
  Clock get clock => const SystemClock();

  @override
  Future<void> init(Future<void> Function(String) onDeepLink) async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleAllEnabled() async {}
}

class MockStreakEngine implements StreakEngine {
  @override
  Future<void> evaluateCatchup(DateTime now) async {}

  @override
  Future<bool> evaluateGoalAfterReview(String dateKey, int nowMs) async =>
      false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('AppShell shows NavigationBar on narrow screens', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();
    final mockNotificationEngine = MockNotificationEngine();
    final mockDb = QeDatabase.forTesting(
      DatabaseConnection(NativeDatabase.memory()),
    );

    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(mockNotificationEngine),
          dbProvider.overrideWithValue(mockDb),
          streakEngineProvider.overrideWithValue(MockStreakEngine()),
        ],
        child: const QeApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    await mockDb.close();
  });

  testWidgets('AppShell shows NavigationRail on wide screens (>= 840)', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();
    final mockNotificationEngine = MockNotificationEngine();

    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(mockNotificationEngine),
        ],
        child: const QeApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Router redirects to onboarding if not completed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': false});
    final prefs = await SharedPreferences.getInstance();
    final mockNotificationEngine = MockNotificationEngine();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(mockNotificationEngine),
        ],
        child: const QeApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Onboarding page shows the welcome message and Get Started.
    expect(find.text('Onboarding'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Sample-pack link opens the import wizard in sample mode', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();
    final db = QeDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(
            MockNotificationEngine(),
          ),
          streakEngineProvider.overrideWithValue(MockStreakEngine()),
        ],
        child: const QeApp(),
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(routerProvider).go('/import', extra: {'sample': true});
    await tester.pump();
    await tester.pump();

    final wizard = tester.widget<ImportWizardScreen>(
      find.byType(ImportWizardScreen),
    );
    expect(wizard.isSample, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  for (final link in ['/session/daily', '/daily']) {
    testWidgets('the reminder/widget link $link opens the daily session '
        '(F-02)', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final prefs = await SharedPreferences.getInstance();
      final db = QeDatabase.forTesting(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dbProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            notificationEngineProvider.overrideWithValue(
              MockNotificationEngine(),
            ),
            streakEngineProvider.overrideWithValue(MockStreakEngine()),
          ],
          child: const QeApp(),
        ),
      );
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      container.read(routerProvider).go(link);
      await tester.pump();
      await tester.pump();

      expect(find.byType(SessionScreen), findsOneWidget);
      final session = tester.widget<SessionScreen>(find.byType(SessionScreen));
      expect(session.args.mode, 'daily');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
}
