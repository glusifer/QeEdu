import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/home/presentation/home_screen.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/session_screen.dart';
import 'package:qe_edu/features/library/presentation/library_screen.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/features/stats/presentation/stats_screen.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockNotificationEngine implements NotificationEngine {
  @override
  Clock get clock => const SystemClock();
  @override
  Future<void> init(Future<void> Function(String) onDeepLink) async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<bool> canBeOnTime() async => false;
  @override
  Future<bool> askToBeOnTime() async => false;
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
  late QeDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    db = QeDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    // Seed some data for Session Screen
    await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p1',
            title: 'Test Pack',
            schemaVersion: 1,
            questionCount: 1,
            importedAt: 0,
            updatedAt: 0,
          ),
        );
    await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(packId: 1, name: 'Test Topic', sortOrder: 1),
        );
    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: 1,
            topicId: 1,
            questionUid: 'q1',
            contentHash: 'hash',
            qtype: 'single',
            stem: 'What is 2+2?',
            optionsJson: jsonEncode(['3', '4', '5']),
            correctJson: jsonEncode([1]), // index 1 is '4'
            explanation: const Value('Basic math'),
          ),
        );
    await db
        .into(db.reviewStates)
        .insert(
          ReviewStatesCompanion.insert(
            questionId: const Value(1),
            srsState: 'learning',
            dueAt: Value(
              const SystemClock().now().millisecondsSinceEpoch - 100000,
            ), // Due in the past
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp(Widget child, ThemeData theme) {
    return ProviderScope(
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationEngineProvider.overrideWithValue(MockNotificationEngine()),
        streakEngineProvider.overrideWithValue(MockStreakEngine()),
      ],
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: qeLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  Future<void> expectGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  /// Unmounts the tree *inside* the test body so drift's stream cleanup runs
  /// while the binding can still drain timers.
  ///
  /// Every screen swept here reaches a drift `.watch()` StreamProvider (Home and
  /// Library via `packsStreamProvider`, Session via the queue). Disposing a
  /// `StreamProvider` calls `StreamQueryStore.markAsClosed`, which schedules a
  /// zero-duration `Timer`. If the ProviderScope is disposed by the framework's
  /// post-test teardown instead, that timer is still pending when
  /// `_verifyInvariants` runs and the test fails with "A Timer is still pending
  /// even after the widget tree was disposed" — intermittently, depending on
  /// whether the timer happened to fire first. Pumping an empty tree here makes
  /// the teardown deterministic.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  group('Accessibility Guidelines - Sweeps', () {
    for (final themeEntry in {
      'Light': QeTheme.lightTheme,
      'Dark': QeTheme.darkTheme,
    }.entries) {
      final themeName = themeEntry.key;
      final theme = themeEntry.value;

      testWidgets('Home Screen meets guidelines ($themeName theme)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildApp(const HomeScreen(), theme));
        await tester.pumpAndSettle();
        await expectGuidelines(tester);
        await disposeTree(tester);
        handle.dispose();
      });

      testWidgets('Library Screen meets guidelines ($themeName theme)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildApp(const LibraryScreen(), theme));
        await tester.pumpAndSettle();
        await expectGuidelines(tester);
        // The import button is named, and the empty state points at the
        // icon that is actually there (upload, not +).
        expect(find.byTooltip('Import Content'), findsOneWidget);
        expect(find.textContaining('+ button'), findsNothing);
        await disposeTree(tester);
        handle.dispose();
      });

      testWidgets('Stats Screen meets guidelines ($themeName theme)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildApp(const StatsScreen(), theme));
        await tester.pumpAndSettle();
        await expectGuidelines(tester);
        await disposeTree(tester);
        handle.dispose();
      });

      testWidgets(
        'Session Screen (Asking & Revealed) meets guidelines ($themeName theme)',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            buildApp(
              const Scaffold(
                body: SessionScreen(args: SessionArgs(mode: 'daily')),
              ),
              theme,
            ),
          );
          await tester.pumpAndSettle();

          // 1. Asking state
          expect(find.text('What is 2+2?'), findsOneWidget);
          await expectGuidelines(tester);

          // 2. Reveal answer
          await tester.tap(find.text('4'));
          await tester.pumpAndSettle();
          expect(find.text('Basic math'), findsOneWidget);

          // 3. Revealed state
          await expectGuidelines(tester);
          await disposeTree(tester);
          handle.dispose();
        },
      );
    }
  });
}
