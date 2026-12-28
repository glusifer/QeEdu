import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  testWidgets('Library opens search, and a result opens its question '
      '(C-09, O-13)', (tester) async {
    await tester.runAsync(() => seedPack(db, chapters: {'Welds': 3}));
    await pumpWholeApp(tester, db);
    await tester.tap(find.text('Library'));
    await settleDb(tester);
    await tester.tap(find.byTooltip('Search Library'));
    await settleDb(tester);

    await tester.enterText(find.byType(TextField), 'Q2');
    await tester.pump(const Duration(milliseconds: 400));
    await settleDb(tester);

    // Readable: at least 4.5 to 1. The bar is transparent, so the page's own
    // background is behind the text.
    final field = find.byType(EditableText);
    final typed = tester.widget<EditableText>(field).style.color!;
    final bar = Theme.of(tester.element(field)).scaffoldBackgroundColor;
    final (a, b) = (typed.computeLuminance(), bar.computeLuminance());
    final ratio = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
    expect(ratio, greaterThan(4.5));

    await tester.tap(find.byType(ListTile));
    await settleDb(tester);
    expect(find.byType(QuestionPreviewSheet), findsOneWidget);
    await closeApp(tester);
  });
}
