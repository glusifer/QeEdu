import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<QuestionWithTopic> question(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        await seedPack(db);
        await db
            .update(db.questions)
            .write(
              const QuestionsCompanion(
                optionsJson: Value('["Alpha","Beta","Gamma"]'),
                correctJson: Value('[1]'),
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
  }) async {
    final qt = await question(tester);
    await pumpOnPhone(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => QuestionPreviewSheet.show(context, qt),
          child: const Text('open'),
        ),
      ),
      overrides: [dbProvider.overrideWithValue(db)],
      size: size,
      textScale: textScale,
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
}
