import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  for (final (name, size, rail) in [
    ('upright phone has the bar', const Size(360, 780), false),
    ('phone held sideways has the rail', const Size(780, 360), true),
  ]) {
    testWidgets(name, (tester) async {
      final db = memoryDb();
      await pumpWholeApp(tester, db, size: size);
      expect(find.byType(NavigationRail), rail ? findsOne : findsNothing);
      expect(find.byType(NavigationBar), rail ? findsNothing : findsOne);
      await closeApp(tester);
      await tester.runAsync(db.close);
    });
  }
}
