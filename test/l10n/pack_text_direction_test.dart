import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/presentation/session_summary_screen.dart';
import 'package:qe_edu/features/library/presentation/question_browser_screen.dart';
import 'package:qe_edu/features/notes/presentation/notes_screen.dart';
import 'package:qe_edu/features/search/presentation/search_screen.dart';

import '../support/pump_app.dart';
import '../support/study_db.dart';

/// With the app in Arabic, the texts of an English pack keep their own order:
/// "cat /kæt/" must not show as "/cat /kæt".
void main() {
  const stem = 'cat /kæt/';
  const explanation = 'A small animal (pet).';
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<Question> open(WidgetTester tester, Widget Function(Question) screen) {
    return _seeded(tester, db, stem, explanation).then((question) async {
      await pumpOnPhone(
        tester,
        screen(question),
        overrides: [
          dbProvider.overrideWithValue(db),
          achievementEngineProvider.overrideWithValue(
            AchievementEngine(db, const SystemClock()),
          ),
        ],
        locale: const Locale('ar'),
      );
      await settleDb(tester);
      return question;
    });
  }

  void expectLeftToRight(WidgetTester tester, String text) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(text, findRichText: true).first,
    );
    expect(paragraph.textDirection, TextDirection.ltr, reason: text);
    expect(paragraph.textAlign, TextAlign.right, reason: text);
  }

  testWidgets('in Browse Questions', (tester) async {
    await open(tester, (q) => QuestionBrowserScreen(packId: q.packId));
    expectLeftToRight(tester, stem);
    await closeApp(tester);
  });

  testWidgets('in My Notes', (tester) async {
    await open(tester, (q) => NotesScreen(packId: q.packId));
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();
    for (final text in [stem, 'See p. 4 (top).', explanation]) {
      expectLeftToRight(tester, text);
    }
    await closeApp(tester);
  });

  testWidgets('in search results', (tester) async {
    await open(tester, (_) => const SearchScreen());
    await tester.enterText(find.byType(TextField), 'cat');
    await tester.pump(const Duration(milliseconds: 400));
    await settleDb(tester);
    expectLeftToRight(tester, stem);
    await closeApp(tester);
  });

  testWidgets('in the session summary', (tester) async {
    await open(
      tester,
      (q) => SessionSummaryScreen(
        totalQuestions: 1,
        correctAnswers: 1,
        finalXp: 10,
        currentStreak: 1,
        previousXp: 0,
        userResponses: [
          QuestionReviewItem(
            question: q,
            isCorrect: true,
            selectedIndices: const [0],
            responseMs: 2500,
          ),
        ],
        isSingleRun: true,
      ),
    );
    for (final text in [stem, 'a pet.', explanation]) {
      expectLeftToRight(tester, text);
    }
    await closeApp(tester);
  });
}

Future<Question> _seeded(
  WidgetTester tester,
  QeDatabase db,
  String stem,
  String explanation,
) async => (await tester.runAsync(() async {
  await seedPack(db);
  await db
      .update(db.questions)
      .write(
        QuestionsCompanion(
          stem: Value(stem),
          optionsJson: const Value('["a pet.","a tool."]'),
          explanation: Value(explanation),
        ),
      );
  final question = await db.select(db.questions).getSingle();
  await db
      .into(db.questionNotes)
      .insert(
        QuestionNote(
          questionId: question.id,
          body: 'See p. 4 (top).',
          updatedAt: 0,
        ),
      );
  return question;
}))!;
