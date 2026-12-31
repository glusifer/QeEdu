import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// An APK built for one processor type once held plugin libraries for the
/// others. A phone that picked one of those would find no Flutter library and
/// couldn't start the app.
void main() {
  test('an APK for one platform keeps only its own libraries', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('gradleProperty("target-platform")'));
    for (final (platform, abi) in [
      ('android-arm64', 'arm64-v8a'),
      ('android-arm', 'armeabi-v7a'),
      ('android-x64', 'x86_64'),
    ]) {
      expect(gradle, contains('"$platform" -> "$abi"'));
    }
    expect(gradle, contains('abiFilters.clear()'));
  });
}
