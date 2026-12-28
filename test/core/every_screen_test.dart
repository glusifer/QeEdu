import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';

import '../support/pump_app.dart';
import '../support/study_db.dart';

/// Opens every screen of the real app and fails when anything runs out of its
/// space (at the largest text on a narrow phone, and with the phone sideways)
/// or when an icon button has no name for a screen reader.
/// German, because its words are the longest.
void main() {
  setUpAll(() async {
    // Real letter widths; the test font's letters are all square.
    for (final (family, path) in [
      ('Inter', 'assets/fonts/Inter.ttf'),
      ('JetBrainsMono', 'assets/fonts/JetBrainsMono.ttf'),
    ]) {
      final bytes = File(path).readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
    PackageInfo.setMockInitialValues(
      appName: 'QeEdu',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  const screens = [
    '/home',
    '/library',
    '/library/search',
    '/library/certifications',
    '/library/generate',
    '/stats',
    '/stats/topics',
    '/stats/retention',
    '/stats/velocity',
    '/stats/heatmap',
    '/stats/sessions',
    '/profile',
    '/profile/settings',
    '/profile/settings/about',
    '/achievements',
    '/import',
  ];
  const screensWithData = [
    ...screens,
    '/library/collections/1',
    '/library/1',
    '/library/1/questions',
    '/library/1/notes',
    '/library/1/chapter/1',
    '/library/1/words/new?chapter=1',
    '/library/1/questions/1',
    '/library/1/words/16',
    '/stats/sessions/1',
  ];

  for (final (name, size, textScale) in [
    ('at 200 % text', const Size(360, 780), 2.0),
    ('sideways', const Size(780, 360), 1.0),
    ('sideways at 200 % text', const Size(780, 360), 2.0),
  ]) {
    for (final hasData in [true, false]) {
      testWidgets('every screen fits $name, '
          '${hasData ? 'with a pack' : 'on the first day'}', (tester) async {
        final db = memoryDb();
        if (hasData) await tester.runAsync(() => _seed(db));
        final dispatcher = tester.platformDispatcher;
        dispatcher.textScaleFactorTestValue = textScale;
        dispatcher.localesTestValue = const [Locale('de')];
        addTearDown(dispatcher.clearAllTestValues);

        // Collected rather than thrown, so one run names every screen that
        // needs work.
        final problems = <String>{};
        void checkButtonsHaveNames(String screen) {
          for (final button in tester.widgetList<IconButton>(
            find.byType(IconButton),
          )) {
            if (button.tooltip == null) {
              problems.add('$screen: ${button.icon} has no name');
            }
          }
        }

        var screen = 'start';
        final onError = FlutterError.onError;
        FlutterError.onError = (details) =>
            problems.add('$screen: ${details.exceptionAsString()}');
        try {
          final container = await pumpWholeApp(tester, db, size: size);
          final router = container.read(routerProvider);
          for (screen in hasData ? screensWithData : screens) {
            router.go(screen);
            await settleDb(tester, rounds: 4);
            // The page before has to be gone: the next one may bring back
            // the shell it belongs to.
            await tester.pump(const Duration(seconds: 1));
            checkButtonsHaveNames(screen);
          }
          if (hasData) {
            screen = 'a question';
            router.go('/session', extra: {'includeNew': true});
            await settleDb(tester, rounds: 5);
            screen = 'an answered question';
            final option = find.byType(QeOptionTile).at(1);
            await tester.ensureVisible(option);
            await tester.tap(option);
            await settleDb(tester, rounds: 5);
            checkButtonsHaveNames(screen);
          } else {
            screen = 'a session with nothing to do';
            router.go('/session');
            await settleDb(tester, rounds: 5);
            expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
            checkButtonsHaveNames(screen);
          }
          await closeApp(tester);
        } finally {
          FlutterError.onError = onError;
        }
        await tester.runAsync(db.close);
        expect(problems, isEmpty);
      });
    }
  }
}

Future<void> _seed(QeDatabase db) async {
  await seedPack(
    db,
    uid: 'IATF 16949 Internal Auditor',
    chapters: {'Audit planning and preparation': 12, 'B': 3},
  );
  const stem =
      'Which document must an internal auditor review first when planning a '
      'process audit under IATF 16949?';
  await db
      .update(db.questions)
      .write(
        const QuestionsCompanion(
          stem: Value(stem),
          explanation: Value('It sets the scope of the audit. $stem'),
          optionsJson: Value(
            '["The audit programme and its objectives for the year",'
            '"The customer scorecard","The control plan","The last invoice"]',
          ),
        ),
      );
  await db
      .into(db.questions)
      .insert(
        QuestionsCompanion.insert(
          packId: 1,
          topicId: 1,
          questionUid: '${ownUidPrefix}1',
          contentHash: 'own',
          qtype: 'single',
          stem: 'Geschwindigkeitsbegrenzung',
          optionsJson: '["speed limit"]',
          correctJson: '[0]',
        ),
      );
  final now = DateTime.now();
  for (var id = 1; id < 9; id++) {
    await logAnswer(
      db,
      id,
      now,
      correct: id.isEven,
      wasNew: true,
      interval: (0, 30),
    );
    await setReviewState(db, id, weakReview);
  }
  await db.learningDao.recordAnswerStats(
    dateKey: dateKey(now),
    isCorrect: true,
    wasNew: true,
    responseMs: 100,
    xpEarned: 1230,
  );
  await db
      .into(db.certifications)
      .insert(
        CertificationsCompanion.insert(
          name: 'Certified Quality Auditor',
          createdAt: 0,
          updatedAt: 0,
          examDate: Value(
            now.add(const Duration(days: 9)).millisecondsSinceEpoch,
          ),
        ),
      );
  await db
      .into(db.collections)
      .insert(
        CollectionsCompanion.insert(
          name: 'Hard ones for the last evening',
          createdAt: 0,
          updatedAt: 0,
        ),
      );
  await db
      .into(db.questionNotes)
      .insert(
        QuestionNotesCompanion.insert(
          questionId: const Value(1),
          body: 'A note',
          updatedAt: 0,
        ),
      );
  await db
      .into(db.sessions)
      .insert(
        SessionsCompanion.insert(
          startedAt: now.millisecondsSinceEpoch,
          endedAt: Value(
            now
                .add(const Duration(minutes: 25, seconds: 40))
                .millisecondsSinceEpoch,
          ),
          mode: 'daily',
          state: 'finished',
          queueJson: '[]',
          answeredCount: const Value(12),
          correctCount: const Value(9),
          xpEarned: const Value(135),
        ),
      );
}
