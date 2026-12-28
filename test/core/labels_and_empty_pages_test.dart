import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/app_router.dart';

import '../support/pump_app.dart';
import '../support/study_db.dart';

void main() {
  Future<void> open(WidgetTester tester, String path) async {
    final db = memoryDb();
    addTearDown(() => tester.runAsync(db.close));
    final container = await pumpWholeApp(tester, db);
    container.read(routerProvider).go(path);
    await settleDb(tester);
  }

  testWidgets('a pack that is gone says so and leads back', (tester) async {
    await open(tester, '/library/99');
    expect(find.text('Pack not found'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the import button does not show an upload', (tester) async {
    await open(tester, '/library');
    expect(
      find.descendant(
        of: find.byType(FloatingActionButton),
        matching: find.byIcon(Icons.download),
      ),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('a maximum interval of 100 years reads "No limit"', (
    tester,
  ) async {
    await open(tester, '/profile/settings');
    final tile = find.widgetWithText(ListTile, 'Maximum interval');
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.descendant(of: tile, matching: find.text('No limit')),
      findsOneWidget,
    );
    await closeApp(tester);
  });
}
