import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/session_screen.dart';
import 'package:qe_edu/features/learning/presentation/session_summary_screen.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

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
    db = memoryDb();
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
          localizationsDelegates: qeLocalizationsDelegates,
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
          localizationsDelegates: qeLocalizationsDelegates,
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

    // The header is one compact line, not three chips (audit U-9).
    // Isolated LTR so Arabic doesn't show "1 / 0".
    expect(find.text('\u20660 / 1\u2069'), findsOneWidget);
    expect(find.textContaining('Total:'), findsNothing);

    // 3. Reveal answer by tapping correct option ('4') for single question
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();

    // The outcome is written out, not shown by colour alone (audit U-7).
    expect(find.text('Your answer · correct'), findsOneWidget);

    // The explanation should be visible
    expect(find.text('Basic math'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Revealing is the commit moment: the answer is saved before Next.
    final logs = await tester.runAsync(() => db.select(db.reviewLog).get());
    expect(logs, hasLength(1));
    expect(logs!.single.wasCorrect, isTrue);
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
          localizationsDelegates: qeLocalizationsDelegates,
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

  testWidgets(
    'SessionScreen header shows learned / total, and repeats only when '
    'there are some (U-9)',
    (tester) async {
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
              correctJson: jsonEncode([1]),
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
              ),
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
            localizationsDelegates: qeLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SessionScreen(args: SessionArgs(mode: 'daily')),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Pill Chips text rendered correctly
      // Isolated LTR so Arabic doesn't show "1 / 0".
      expect(find.text('\u20660 / 1\u2069'), findsOneWidget);
      expect(find.textContaining('to repeat'), findsNothing);
    },
  );

  testWidgets(
    'SessionSummaryScreen renders Question Review List and Filter Chips',
    (tester) async {
      const q1 = Question(
        id: 1,
        packId: 1,
        topicId: 1,
        questionUid: 'q1',
        contentHash: 'hash',
        qtype: 'single',
        stem: 'What is API 570?',
        optionsJson: '["Piping Code","Vessel Code","Tank Code"]',
        correctJson: '[0]',
        explanation: 'API 570 covers piping inspection',
        reference: 'API 570',
        subtopic: 'General',
        difficulty: 1,
        tags: '',
        mediaJson: '[]',
        isActive: true,
      );

      const reviewItem = QuestionReviewItem(
        question: q1,
        isCorrect: false,
        selectedIndices: [1], // User selected 'Vessel Code' (wrong)
        responseMs: 2500,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementEngineProvider.overrideWithValue(
              AchievementEngine(db, const SystemClock()),
            ),
          ],
          child: MaterialApp(
            theme: QeTheme.lightTheme,
            localizationsDelegates: qeLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SessionSummaryScreen(
              totalQuestions: 1,
              correctAnswers: 0,
              finalXp: 10,
              currentStreak: 1,
              previousXp: 0,
              userResponses: [reviewItem],
              isSingleRun: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Summary title, filter chips, and question review card
      expect(find.text('Review Questions & Answers'), findsOneWidget);
      expect(find.text('All (1)'), findsOneWidget);
      expect(find.text('Incorrect (1)'), findsOneWidget);
      expect(find.text('What is API 570?'), findsOneWidget);
      expect(find.text('❌ Your Answer'), findsOneWidget);
      expect(find.text('✅ Correct Answer'), findsOneWidget);
      expect(find.text('API 570 covers piping inspection'), findsOneWidget);
    },
  );

  testWidgets('the summary leaves room for the answers at 200 % text', (
    tester,
  ) async {
    await pumpOnPhone(
      tester,
      const SessionSummaryScreen(
        totalQuestions: 1,
        correctAnswers: 0,
        finalXp: 10,
        currentStreak: 1,
        previousXp: 0,
        userResponses: [
          QuestionReviewItem(
            question: Question(
              id: 1,
              packId: 1,
              topicId: 1,
              questionUid: 'q1',
              contentHash: 'hash',
              qtype: 'single',
              stem: 'What is API 570?',
              optionsJson: '["Piping Code","Vessel Code","Tank Code"]',
              correctJson: '[0]',
              explanation: '',
              reference: '',
              subtopic: '',
              difficulty: 1,
              tags: '',
              mediaJson: '[]',
              isActive: true,
            ),
            isCorrect: false,
            selectedIndices: [1],
            responseMs: 2500,
          ),
        ],
        isSingleRun: true,
      ),
      overrides: [
        achievementEngineProvider.overrideWithValue(
          AchievementEngine(db, const SystemClock()),
        ),
      ],
      textScale: 2,
      locale: const Locale('ru'),
    );
    await tester.pumpAndSettle();
    for (final answer in ['Piping Code', 'Vessel Code']) {
      expect(
        tester.getSize(find.text(answer, skipOffstage: false)).width,
        greaterThan(150),
        reason: answer,
      );
    }
  });

  testWidgets(
    'SessionSummaryScreen renders original clean summary when isSingleRun is false',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementEngineProvider.overrideWithValue(
              AchievementEngine(db, const SystemClock()),
            ),
          ],
          child: MaterialApp(
            theme: QeTheme.lightTheme,
            localizationsDelegates: qeLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SessionSummaryScreen(
              totalQuestions: 10,
              correctAnswers: 8,
              finalXp: 50,
              currentStreak: 5,
              previousXp: 100,
              isSingleRun: false,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify original summary format
      expect(find.text('80%'), findsOneWidget);
      expect(find.text('8 / 10 correct'), findsOneWidget);
      expect(find.text('Review Questions & Answers'), findsNothing);
    },
  );

  testWidgets(
    'abandoning session sets status to SessionStatus.abandoned without redirecting to summary',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          dbProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(
            MockNotificationEngine(),
          ),
          streakEngineProvider.overrideWithValue(MockStreakEngine()),
        ],
      );

      const args = SessionArgs(mode: 'daily');
      final notifier = container.read(sessionStateProvider(args).notifier);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: QeTheme.lightTheme,
            localizationsDelegates: qeLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: SessionScreen(args: args)),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Call abandon
      await notifier.abandon();
      await tester.pump();

      // Verify status is abandoned
      final state = container.read(sessionStateProvider(args));
      expect(state.status, SessionStatus.abandoned);
      // Verify no summary screen was pushed
      expect(find.text('Session Complete!'), findsNothing);
    },
  );

  testWidgets('an answer that cannot be saved is reported, with Retry '
      '(C-13)', (tester) async {
    await tester.runAsync(() => seedPack(db, chapters: {'T': 2}));
    await tester.runAsync(
      () => db.customStatement(
        'CREATE TRIGGER full BEFORE INSERT ON review_log '
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      ),
    );
    await pumpOnPhone(
      tester,
      const SessionScreen(args: SessionArgs()),
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        streakEngineProvider.overrideWithValue(MockStreakEngine()),
      ],
    );
    await settleDb(tester);
    await tester.tap(find.text('A').last);
    await settleDb(tester);
    await tester.tap(find.text('Next'));
    await settleDb(tester);
    expect(find.textContaining("couldn't be saved"), findsOneWidget);

    await tester.runAsync(() => db.customStatement('DROP TRIGGER full'));
    await tester.tap(find.text('Retry'));
    await settleDb(tester);
    expect(await tester.runAsync(() => db.select(db.reviewLog).get()), [
      isA<ReviewLogEntry>(),
    ]);
    await closeApp(tester);
  });
}
