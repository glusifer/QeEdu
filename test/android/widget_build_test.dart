import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// Static checks that the Glance home-screen widget can work (audit F-07).
void main() {
  test('the widget reads the database file the app writes', () {
    final helper = File(
      'android/app/src/main/kotlin/com/qualityedify/qe_edu/widget/'
      'QeWidgetDataHelper.kt',
    ).readAsStringSync();
    final dbName = RegExp(
      r'DB_NAME\s*=\s*"([^"]+)"',
    ).firstMatch(helper)?.group(1);
    expect(dbName, qeDatabaseFileName);
  });

  test('Glance @Composable code is built with the Compose compiler', () {
    final settings = File('android/settings.gradle.kts').readAsStringSync();
    final app = File('android/app/build.gradle.kts').readAsStringSync();
    expect(settings, contains('org.jetbrains.kotlin.plugin.compose'));
    expect(app, contains('id("org.jetbrains.kotlin.plugin.compose")'));
    expect(app, contains('compose = true'));
  });
}
