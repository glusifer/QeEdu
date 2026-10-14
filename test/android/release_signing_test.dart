import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Release builds are signed with the Play upload key, never the debug key,
/// and the key never enters git (audit F-08).
void main() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();

  test('release builds use a release signing config from key.properties', () {
    expect(gradle, contains('key.properties'));
    expect(gradle, contains('create("release")'));
    expect(
      RegExp(
        r'release\s*\{[^}]*signingConfig\s*=\s*signingConfigs\.getByName\("release"\)',
      ).hasMatch(gradle),
      isTrue,
    );
  });

  test('the key file and keystores are git-ignored', () {
    final ignore = File('android/.gitignore').readAsStringSync();
    expect(ignore, contains('key.properties'));
    expect(ignore, contains('**/*.jks'));
  });

  test('a key.properties template documents the fields', () {
    final template = File('android/key.properties.example').readAsStringSync();
    for (final field in [
      'storeFile',
      'storePassword',
      'keyAlias',
      'keyPassword',
    ]) {
      expect(template, contains('$field='));
    }
  });
}
