import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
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
}
