import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The on-device performance check needs a profile-mode test APK; Patrol
/// failed with "assembleProfileAndroidTest not found" without this.
void main() {
  test('the test build type can be switched to profile, debug by default', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(
      gradle,
      contains(
        'testBuildType = System.getenv("QE_TEST_BUILD_TYPE") ?: "debug"',
      ),
    );
  });
}
