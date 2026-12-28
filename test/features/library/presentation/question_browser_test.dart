import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/library/presentation/question_browser_screen.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

/// Counts the question rows that leave the database.
class _RowCounter extends QueryInterceptor {
  int questions = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await super.runSelect(executor, statement, args);
    if (rows.isNotEmpty && rows.first.keys.any((k) => k.endsWith('stem'))) {
      questions += rows.length;
    }
    return rows;
  }
}

void main() {
  testWidgets('a large pack is read page by page, and rows show the question '
      '(C-31, O-16)', (tester) async {
    final counter = _RowCounter();
    final db = QeDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory().interceptWith(counter),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.runAsync(() => seedPack(db, chapters: {'A': 400, 'B': 30}));
    await pumpOnPhone(
      tester,
      const QuestionBrowserScreen(packId: 1),
      overrides: [dbProvider.overrideWithValue(db)],
    );
    await settleDb(tester);
    expect(find.text('Q1'), findsOneWidget);
    expect(counter.questions, lessThanOrEqualTo(100));

    // To the end of the list.
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    position.jumpTo(position.maxScrollExtent);
    await settleDb(tester);
    expect(find.text('Q430'), findsOneWidget);
    expect(counter.questions, lessThanOrEqualTo(150));

    await tester.tap(find.byTooltip('Filter Questions'));
    await settleDb(tester);
    expect(find.text('One answer'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'B'));
    await tester.pump();
    await tester.tap(find.text('Apply Filters'));
    await settleDb(tester);
    // Back at the top, with chapter B only.
    expect(find.text('Q401'), findsOneWidget);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
