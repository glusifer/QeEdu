import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/router/app_router.dart';

import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

void main() {
  testWidgets('chapters of the same name can be told apart and opened (G-14)', (
    tester,
  ) async {
    final db = memoryDb();
    await tester.runAsync(() async {
      for (final uid in ['ISO 9001', 'IATF 16949']) {
        await seedPack(db, uid: uid, chapters: {'Audits': 1});
      }
      for (var i = 0; i < 5; i++) {
        await logAnswer(db, 1, DateTime.now(), correct: false);
        await logAnswer(db, 2, DateTime.now());
      }
    });
    final container = await pumpWholeApp(tester, db);
    container.read(routerProvider).go('/stats/topics');
    await settleDb(tester);

    expect(find.text('Audits'), findsNWidgets(2));
    expect(find.text('ISO 9001'), findsOneWidget);
    await tester.tap(find.text('IATF 16949'));
    await settleDb(tester);
    expect(currentPath(container), '/library/2/chapter/2');
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
