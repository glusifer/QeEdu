import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/main.dart' as app;

/// Progress survives a pack update, and both a pack update and a pack deletion
/// can be undone, with the real database file and app folders (audit C-01,
/// O-F1).
///
/// Run: `patrol test` (or `dart run tool/check.dart --device`).
void main() {
  patrolTest('pack update and deletion keep progress and can be undone', (
    $,
  ) async {
    final testOnError = FlutterError.onError;
    app.main();
    FlutterError.onError = testOnError;
    await $.pumpAndSettle();

    BuildContext root() => rootNavigatorKey.currentContext!;

    Future<int> studied() async {
      final db = ProviderScope.containerOf(root()).read(dbProvider);
      final rows = await (db.select(
        db.reviewStates,
      )..where((r) => r.lastReviewedAt.isNotNull())).get();
      return rows.length;
    }

    // Import the sample pack and answer one question.
    await $('Try the Sample Pack').waitUntilVisible();
    await $('Try the Sample Pack').tap();
    await $('Import').waitUntilVisible();
    await $('Import').tap();
    await $('Go to Library').waitUntilVisible();
    await $('Go to Library').tap();
    await $(NavigationBar).$('Home').tap();
    await $('Start daily session').tap();
    await $(QeOptionTile).first.waitUntilVisible();
    await $(QeOptionTile).first.tap();
    await $('Explanation').waitUntilVisible();
    await $('Next').tap();
    await $(QeOptionTile).first.waitUntilVisible();
    expect(await studied(), 1);

    // Import it again: an update, which keeps the answer.
    root().go('/import', extra: {'sample': true});
    await $('Update pack').waitUntilVisible();
    await $('Update pack').tap();
    await $('Undo update').waitUntilVisible();
    expect(await studied(), 1);

    // Undo restarts the app on the safety copy.
    await $('Undo update').tap();
    await $(NavigationBar).waitUntilVisible();
    expect(await studied(), 1);

    // Delete the pack, then take that back.
    await $(NavigationBar).$('Library').tap();
    await $('Welcome to qeEdu').tap();
    await $(PopupMenuButton<String>).tap();
    await $('Delete Pack?').tap();
    await $('Delete').tap();
    await $('Undo').waitUntilVisible();
    expect(await studied(), 0);
    await $('Undo').tap();
    await $(NavigationBar).waitUntilVisible();
    await $(NavigationBar).$('Library').tap();
    await $('Welcome to qeEdu').waitUntilVisible();
    expect(await studied(), 1);
  });
}
