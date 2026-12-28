import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> openEditor(
    WidgetTester tester, {
    required String type,
    required String options,
    required String correct,
  }) async {
    await tester.runAsync(() async {
      await seedPack(db);
      await db
          .update(db.questions)
          .write(
            QuestionsCompanion(
              stem: const Value('cat'),
              qtype: Value(type),
              optionsJson: Value(options),
              correctJson: Value(correct),
            ),
          );
    });
    final app = await pumpWholeApp(tester, db);
    app.read(routerProvider).go('/library/1/questions');
    await settleDb(tester);
    await tester.tap(find.text('cat'));
    await settleDb(tester);
    await tester.tap(find.byTooltip('Edit question'));
    await settleDb(tester);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settleDb(tester);
  }

  Future<Question> question(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.questions).getSingle()))!;

  testWidgets('the preview shows a change at once, and the way back', (
    tester,
  ) async {
    await openEditor(
      tester,
      type: 'single',
      options: '["кот","пёс","дом"]',
      correct: '[1]',
    );
    await tester.enterText(field('Question *'), '');
    await save(tester);
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(field('Question *'), 'the cat');
    await tester.tap(find.byType(Radio<int>).first);
    await tester.enterText(field('Answer C'), 'КОТ');
    await save(tester);
    expect(find.text('Two answers are the same.'), findsOneWidget);
    await tester.enterText(field('Answer C'), '');
    await save(tester);

    final changed = await question(tester);
    expect(changed.stem, 'the cat');
    expect(changed.optionsJson, '["кот","пёс"]');
    expect(changed.correctJson, '[0]');
    expect(find.text('Edited by you'), findsOneWidget);
    expect(
      find.text('the cat'),
      findsNWidgets(3),
      reason: 'list, preview and its speaker button',
    );

    await tester.tap(find.byTooltip('Edit question'));
    await settleDb(tester);
    await tester.tap(find.byTooltip('Restore original'));
    await settleDb(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await settleDb(tester);
    expect(find.text('Edited by you'), findsNothing);
    expect((await question(tester)).optionsJson, '["кот","пёс","дом"]');
    await closeApp(tester);
  });

  testWidgets('several right answers, one of them new', (tester) async {
    await openEditor(
      tester,
      type: 'multi',
      options: '["a","b"]',
      correct: '[0]',
    );
    await tester.tap(find.byType(Checkbox).last);
    await tester.pump();
    await save(tester);
    expect(find.textContaining('leave at least one wrong'), findsOneWidget);

    await tester.tap(find.text('Add answer'));
    await tester.pump();
    await tester.enterText(field('Answer C'), 'c');
    await save(tester);
    final q = await question(tester);
    expect((q.optionsJson, q.correctJson), ('["a","b","c"]', '[0,1]'));
    await closeApp(tester);
  });

  testWidgets('true or false keeps its two answers', (tester) async {
    await openEditor(
      tester,
      type: 'truefalse',
      options: '["True","False"]',
      correct: '[0]',
    );
    expect(find.text('Add answer'), findsNothing);
    expect(field('Answer A'), findsNothing);
    await tester.tap(find.byType(Radio<int>).last);
    await tester.pump();
    await save(tester);
    final q = await question(tester);
    expect((q.optionsJson, q.correctJson), ('["True","False"]', '[1]'));
    await closeApp(tester);
  });
}
