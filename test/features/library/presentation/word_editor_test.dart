import 'package:drift/drift.dart' show StringExpressionOperators;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  final save = find.widgetWithText(FilledButton, 'Add word');

  Future<List<Question>> own(WidgetTester tester) async =>
      (await tester.runAsync(
        () => (db.select(
          db.questions,
        )..where((q) => q.questionUid.like('$ownUidPrefix%'))).get(),
      ))!;

  testWidgets('words are added one after the other, then learned', (
    tester,
  ) async {
    await tester.runAsync(() => seedPack(db, chapters: {'Home': 2, 'City': 2}));
    final app = await pumpWholeApp(tester, db);
    app.read(routerProvider).go('/library/1');
    await settleDb(tester);
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add word'));
    await settleDb(tester);
    expect(currentPath(app), '/library/1/words/new');

    // Chapter, word and answer are missing.
    await tester.tap(save);
    await settleDb(tester);
    expect(find.text('Required'), findsNWidgets(2));
    expect(find.text('Choose a chapter'), findsWidgets);
    expect(await own(tester), isEmpty);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await settleDb(tester);
    await tester.tap(find.text('City').last);
    await settleDb(tester);
    await tester.enterText(field('Word *'), ' bridge ');
    await tester.enterText(field('Answer *'), 'мост');
    await tester.tap(save);
    await settleDb(tester);
    expect(find.text('“bridge” added to City'), findsOneWidget);
    expect(find.text('bridge'), findsNothing, reason: 'ready for the next');
    expect(find.text('Required'), findsNothing);

    // The chapter stays chosen.
    await tester.enterText(field('Word *'), 'train');
    await tester.enterText(field('Answer *'), 'поезд');
    await tester.enterText(field('Wrong answer 1'), 'Поезд');
    await tester.tap(save);
    await settleDb(tester);
    expect(find.text('This is the right answer'), findsOneWidget);
    await tester.enterText(field('Wrong answer 1'), 'самолёт');
    await tester.tap(save);
    await settleDb(tester);

    final words = await own(tester);
    expect([for (final w in words) w.stem], ['bridge', 'train']);
    expect([for (final w in words) w.topicId], [2, 2]);
    expect(words.last.optionsJson, '["поезд","самолёт"]');

    // Nothing typed, so back leaves without asking.
    await tester.binding.handlePopRoute();
    await settleDb(tester);
    expect(currentPath(app), '/library/1');

    app.read(routerProvider).go('/session');
    await settleDb(tester);
    expect(find.widgetWithText(SelectableText, 'bridge'), findsOneWidget);
    // It can be heard, like any word (docs/pack_format.md, section 12.12).
    expect(find.widgetWithText(FilledButton, 'bridge'), findsOneWidget);
    // Its own answer, the other word's, and the one all seeded questions have.
    final choices = {
      for (final t in tester.widgetList<QeOptionTile>(
        find.byType(QeOptionTile),
      ))
        t.text,
    };
    expect(choices, {'мост', 'поезд', 'A'});
    await tester.tap(find.text('мост'));
    await settleDb(tester);
    final correct = tester
        .widgetList<QeOptionTile>(find.byType(QeOptionTile))
        .singleWhere((t) => t.isCorrect);
    expect(correct.text, 'мост');
    await closeApp(tester);
  });

  testWidgets('a chapter adds to itself, and back asks before losing text', (
    tester,
  ) async {
    await tester.runAsync(() => seedPack(db, chapters: {'Home': 1, 'City': 1}));
    final app = await pumpWholeApp(tester, db);
    app.read(routerProvider).go('/library/1/chapter/2');
    await settleDb(tester);
    await tester.tap(find.byTooltip('Add word'));
    await settleDb(tester);
    expect(find.text('City'), findsOneWidget);

    await tester.enterText(field('Word *'), 'bridge');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await settleDb(tester);
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settleDb(tester);
    expect(find.text('bridge'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settleDb(tester);
    await tester.tap(find.text('Leave'));
    await settleDb(tester);
    expect(currentPath(app), '/library/1/chapter/2');
    expect(await own(tester), isEmpty);
    await closeApp(tester);
  });

  testWidgets('an added word can be changed and deleted from the browser', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await seedPack(db);
      await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              packId: 1,
              topicId: 1,
              questionUid: '${ownUidPrefix}1',
              contentHash: '',
              qtype: 'single',
              stem: 'brige',
              optionsJson: '["мост"]',
              correctJson: '[0]',
            ),
          );
    });
    final app = await pumpWholeApp(tester, db);
    Future<void> edit(String word) async {
      app.read(routerProvider).go('/library/1/questions');
      await settleDb(tester);
      expect(find.textContaining('Added by you'), findsOneWidget);
      await tester.tap(find.text(word));
      await settleDb(tester);
      await tester.tap(find.byTooltip('Edit word'));
      await settleDb(tester);
    }

    await edit('brige');
    await tester.enterText(field('Word *'), 'bridge');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settleDb(tester);
    expect(currentPath(app), '/library/1/questions');
    expect(
      find.text('bridge'),
      findsNWidgets(3),
      reason: 'list, preview and its speaker button',
    );
    await tester.tap(find.byTooltip('Close'));
    await settleDb(tester);

    await edit('bridge');
    await tester.tap(find.byTooltip('Delete'));
    await settleDb(tester);
    await tester.tap(find.text('Delete'));
    await settleDb(tester);
    expect(await own(tester), isEmpty);
    expect(find.text('bridge'), findsNothing);
    expect(currentPath(app), '/library/1/questions');
    expect(find.byTooltip('Close'), findsNothing, reason: 'no empty preview');
    await closeApp(tester);
  });
}
