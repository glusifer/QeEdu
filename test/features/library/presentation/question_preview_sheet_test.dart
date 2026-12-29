import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';
import 'package:qe_edu/features/speech/data/word_speaker.dart';

import '../../../support/fake_speaker.dart';
import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

void main() {
  late QeDatabase db;
  late FakeSpeaker speaker;

  setUp(() {
    db = memoryDb();
    speaker = FakeSpeaker();
  });
  tearDown(() => db.close());

  Future<QuestionWithTopic> question(WidgetTester tester, String? stem) async =>
      (await tester.runAsync(() async {
        await seedPack(db);
        await db
            .update(db.questions)
            .write(
              QuestionsCompanion(
                stem: Value.absentIfNull(stem),
                optionsJson: const Value('["Alpha","Beta","Gamma"]'),
                correctJson: const Value('[1]'),
              ),
            );
        return QuestionWithTopic(
          await db.select(db.questions).getSingle(),
          await db.select(db.topics).getSingle(),
        );
      }))!;

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(360, 780),
    double textScale = 1,
    String? stem,
    Locale locale = const Locale('en'),
  }) async {
    final qt = await question(tester, stem);
    await pumpOnPhone(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => QuestionPreviewSheet.show(context, qt),
          child: const Text('open'),
        ),
      ),
      overrides: [
        dbProvider.overrideWithValue(db),
        wordSpeakerProvider.overrideWithValue(speaker),
      ],
      size: size,
      textScale: textScale,
      locale: locale,
    );
    await tester.tap(find.text('open'));
    await settleDb(tester);
  }

  testWidgets('the preview marks the correct answer (O-07)', (tester) async {
    await open(tester);
    final beta = find.ancestor(
      of: find.text('Beta'),
      matching: find.byType(Row),
    );
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(
      find.descendant(
        of: beta.first,
        matching: find.byIcon(Icons.check_circle),
      ),
      findsOneWidget,
    );
  });

  testWidgets('it scrolls in landscape and at 200 % text (O-12)', (
    tester,
  ) async {
    await open(tester, size: const Size(640, 300), textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Gamma'),
      50,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('the preview says the words of a card, the answer too', (
    tester,
  ) async {
    await open(tester, stem: 'бета');
    await tester.tap(find.widgetWithText(FilledButton, 'Beta'));
    await tester.pump();
    expect(speaker.said, ['Beta']);
    speaker.end();
    await tester.pump();
  });

  testWidgets('a note can be written from the preview, as My Notes says', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Question Note'));
    await settleDb(tester);
    await tester.enterText(find.byType(TextField), 'Remember this');
    await tester.tap(find.text('Save Note'));
    await settleDb(tester);

    final note = await tester.runAsync(
      () => db.select(db.questionNotes).getSingle(),
    );
    expect(note!.body, 'Remember this');
    expect(find.byIcon(Icons.note), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the preview leads to the collections', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Add to collection'));
    await settleDb(tester);
    await tester.tap(find.text('New Collection'));
    await settleDb(tester);
    await tester.enterText(find.byType(TextField), 'Hard ones');
    await tester.tap(find.text('Create'));
    await settleDb(tester);
    await tester.tapAt(const Offset(10, 10));
    await settleDb(tester);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('English text keeps its order with the app in Arabic', (
    tester,
  ) async {
    await open(tester, stem: 'cat /kæt/', locale: const Locale('ar'));
    for (final text in ['cat /kæt/', 'A.', 'Alpha']) {
      expect(
        tester.renderObject<RenderParagraph>(find.text(text)).textDirection,
        TextDirection.ltr,
        reason: text,
      );
    }
    await closeApp(tester);
  });

  testWidgets('Save Note stays above the keyboard with the phone sideways', (
    tester,
  ) async {
    // A Redmi Note 8 Pro on its side, with the keyboard open.
    await open(tester, size: const Size(851, 393));
    await tester.tap(find.byTooltip('Question Note'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 230);
    await settleDb(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(ElevatedButton)).bottom,
      lessThanOrEqualTo(393 - 230),
    );
    await tester.enterText(find.byType(TextField), 'Remember this');
    await tester.tap(find.text('Save Note'));
    await settleDb(tester);
    final note = await tester.runAsync(
      () => db.select(db.questionNotes).getSingle(),
    );
    expect(note!.body, 'Remember this');
    await closeApp(tester);
  });
}
