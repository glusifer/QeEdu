import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

/// Screens opened from Home lead back to it (audit O-08).
void main() {
  late QeDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<void> opensAndGoesBack(
    WidgetTester tester,
    String label,
    String path,
  ) async {
    final app = await pumpWholeApp(tester, db);
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await settleDb(tester);
    expect(currentPath(app), path);

    // What the Android back button does.
    await tester.binding.handlePopRoute();
    await settleDb(tester);
    expect(currentPath(app), '/home');
    await closeApp(tester);
  }

  testWidgets('import', (tester) async {
    await opensAndGoesBack(tester, 'Import Pack', '/import');
  });

  testWidgets('achievements', (tester) async {
    await tester.runAsync(() => seedPack(db));
    await opensAndGoesBack(tester, 'Trophy Room', '/achievements');
  });
}
