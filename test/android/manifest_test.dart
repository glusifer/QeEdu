import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static checks on the Android manifest (audit F-01, F-09).
void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('declares the receivers that deliver scheduled notifications (F-01)', () {
    // flutter_local_notifications README, "AndroidManifest.xml setup".
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver',
      ),
    );
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.'
        'ScheduledNotificationBootReceiver',
      ),
    );
    expect(manifest, contains('android.intent.action.BOOT_COMPLETED'));
    expect(manifest, contains('android.intent.action.MY_PACKAGE_REPLACED'));
  });

  test('asks for no exact-alarm permission: every schedule is inexact '
      '(F-09, Play policy)', () {
    expect(manifest, isNot(contains('USE_EXACT_ALARM')));
    expect(manifest, isNot(contains('SCHEDULE_EXACT_ALARM')));
  });

  test('Android backup includes the study database on purpose (F-34)', () {
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    for (final name in ['data_extraction_rules', 'backup_rules']) {
      final rules = File(
        'android/app/src/main/res/xml/$name.xml',
      ).readAsStringSync();
      expect(rules, contains('path="app_flutter/"'));
      expect(rules, contains('domain="sharedpref"'));
    }
  });

  test('reminders have their own one-colour icon, kept in release builds '
      '(O-10)', () {
    const res = 'android/app/src/main/res';
    final engine = File(
      'lib/features/notifications/domain/notification_engine.dart',
    ).readAsStringSync();
    final name = RegExp(
      r"AndroidInitializationSettings\('(\w+)'\)",
    ).firstMatch(engine)!.group(1)!;

    final icon = File('$res/drawable/$name.xml').readAsStringSync();
    expect(
      RegExp('fillColor="(.*?)"').allMatches(icon).map((m) => m[1]).toSet(),
      {'#FFFFFF'},
    );
    expect(
      File('$res/raw/keep.xml').readAsStringSync(),
      contains('@drawable/$name'),
    );
  });
}
