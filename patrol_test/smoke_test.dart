import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/main.dart' as app;

/// First-run smoke test on a real device. Each Patrol test starts from
/// cleared app data (clearPackageData in android/app/build.gradle.kts), and
/// a fresh install opens straight on Home (onboarding is skipped by default).
///
/// Run: `patrol test` (or `dart run tool/check.dart --device`).
void main() {
  patrolTest('first run: sample pack, answer one question', ($) async {
    // main() installs the app's own FlutterError.onError; put the test
    // framework's handler back so failures fail the test instead of hanging.
    final testOnError = FlutterError.onError;
    app.main();
    FlutterError.onError = testOnError;
    await $.pumpAndSettle();

    // Empty Home → load the bundled sample pack.
    await $('No Packs Yet').waitUntilVisible();
    await $('Try the Sample Pack').tap();

    // Import wizard: validation report → import → done.
    await $('Import').waitUntilVisible();
    await $('Import').tap();
    await $('Go to Library').waitUntilVisible();
    await $('Go to Library').tap();

    expect($('Welcome to qeEdu'), findsWidgets);

    // Home → start the daily session.
    await $(NavigationBar).$('Home').tap();
    await $('Start daily session').tap();

    // Answer the first question (single choice auto-reveals).
    await $(QeOptionTile).first.waitUntilVisible();
    await $(QeOptionTile).first.tap();
    await $('Explanation').waitUntilVisible();
    await $('Next').tap();

    // The session advances to another question.
    await $(QeOptionTile).first.waitUntilVisible();
  });
}
