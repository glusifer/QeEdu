import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/collections/presentation/collection_detail_screen.dart';
import 'package:qe_edu/features/collections/presentation/collection_picker_sheet.dart';
import 'package:qe_edu/features/collections/presentation/collections_screen.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  testWidgets('the starred collection has a translated name and no menu '
      '(C-16)', (tester) async {
    final db = memoryDb();
    await tester.runAsync(() async {
      await seedPack(db);
      final repo = CollectionsRepository(db, const SystemClock());
      await repo.createCollection('Exam Day');
      await repo.toggleStarred(1);
    });
    await pumpOnPhone(
      tester,
      const Scaffold(body: CollectionsScreen()),
      overrides: [dbProvider.overrideWithValue(db)],
      locale: const Locale('de'),
    );
    await settleDb(tester);

    expect(find.text('Markierte'), findsOneWidget);
    // Only the learner's own collection can be renamed or deleted.
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await settleDb(tester);
    expect(find.text('Löschen'), findsOneWidget);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('deleting a collection asks first', (tester) async {
    final db = memoryDb();
    await tester.runAsync(
      () => CollectionsRepository(
        db,
        const SystemClock(),
      ).createCollection('Exam Day'),
    );
    await pumpOnPhone(
      tester,
      const Scaffold(body: CollectionsScreen()),
      overrides: [dbProvider.overrideWithValue(db)],
    );
    await settleDb(tester);

    Future<void> delete({required String answer}) async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await settleDb(tester);
      await tester.tap(find.text('Delete'));
      await settleDb(tester);
      expect(find.text('Delete “Exam Day”?'), findsOneWidget);
      await tester.tap(find.text(answer).last);
      await settleDb(tester);
    }

    await delete(answer: 'Cancel');
    // Back to the menu; close it.
    await tester.tapAt(const Offset(10, 10));
    await settleDb(tester);
    expect(find.text('Exam Day'), findsOneWidget);
    await delete(answer: 'Delete');
    expect(find.text('Exam Day'), findsNothing);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('an open collection shows its own name without being told', (
    tester,
  ) async {
    final db = memoryDb();
    await tester.runAsync(() async {
      await seedPack(db);
      await CollectionsRepository(db, const SystemClock()).toggleStarred(1);
    });
    await pumpOnPhone(
      tester,
      const CollectionDetailScreen(collectionId: 1),
      overrides: [dbProvider.overrideWithValue(db)],
      locale: const Locale('de'),
    );
    await settleDb(tester);
    expect(find.text('Markierte'), findsOneWidget);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('a question goes into a collection of my own, and out again', (
    tester,
  ) async {
    final db = memoryDb();
    final repo = CollectionsRepository(db, const SystemClock());
    final own = (await tester.runAsync(() async {
      await seedPack(db);
      await repo.toggleStarred(1);
      return repo.createCollection('Exam Day');
    }))!;
    Future<List<int>> ids() async =>
        (await tester.runAsync(() => repo.getQuestionIds(own)))!;

    await pumpOnPhone(
      tester,
      CollectionDetailScreen(collectionId: own),
      overrides: [dbProvider.overrideWithValue(db)],
    );
    await settleDb(tester);
    // Not the star: that is for Starred only.
    expect(find.textContaining('tap the bookmark icon'), findsOneWidget);

    await pumpOnPhone(
      tester,
      const Scaffold(body: CollectionPickerSheet(questionId: 1)),
      overrides: [dbProvider.overrideWithValue(db)],
    );
    await settleDb(tester);
    // Starred has its own button.
    expect(find.byType(CheckboxListTile), findsOneWidget);
    await tester.tap(find.text('Exam Day'));
    await settleDb(tester);
    expect(await ids(), [1]);
    await tester.tap(find.text('Exam Day'));
    await settleDb(tester);
    expect(await ids(), isEmpty);

    await tester.tap(find.text('New Collection'));
    await settleDb(tester);
    await tester.enterText(find.byType(TextField), 'Hard ones');
    await tester.tap(find.text('Create'));
    await settleDb(tester);
    final boxes = tester.widgetList<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect([for (final box in boxes) box.value], [false, true]);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
