import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  testWidgets('an English pack title keeps its number in front in Arabic', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const title = '2000 English words in pictures';
    final db = memoryDb();
    await tester.runAsync(() async {
      await seedPack(db);
      await db
          .update(db.packs)
          .write(const PacksCompanion(title: Value(title)));
    });
    await pumpOnPhone(
      tester,
      const ProfileScreen(),
      size: const Size(400, 3000),
      locale: const Locale('ar'),
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    await settleDb(tester);
    final text = tester.widget<Text>(find.text(title));
    expect(text.textDirection, TextDirection.ltr);
    expect(text.textAlign, TextAlign.right);
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
