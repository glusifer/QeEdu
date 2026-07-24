import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late QeDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('SessionScreen shows loading then empty state if no questions', (
    tester,
  ) async {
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
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SessionScreen(args: SessionArgs(mode: 'daily')),
          ),
        ),
      ),
    );

    // Initial loading state
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    // Finished empty state
    expect(find.text('All Caught Up!'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });

  testWidgets('SessionScreen shows question and reveals answer', (
    tester,
  ) async {
    // 1. Setup DB with one due question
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
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SessionScreen(args: SessionArgs(mode: 'daily')),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 2. Question should be displayed
    expect(find.text('What is 2+2?'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    // 3. Reveal answer by tapping correct option ('4') for single question
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();

    // The explanation should be visible
    expect(find.text('Basic math'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('SessionScreen shows highlighted explanation for wrong answer', (
    tester,
  ) async {
    // 1. Setup DB with one due question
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
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SessionScreen(args: SessionArgs(mode: 'daily')),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 2. Question should be displayed
    expect(find.text('What is 2+2?'), findsOneWidget);

    // 3. Reveal answer by tapping WRONG option ('3')
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();

    // The explanation should be visible
    expect(find.text('Basic math'), findsOneWidget);

    // We should see the error icon indicating a wrong answer styling
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });
}
