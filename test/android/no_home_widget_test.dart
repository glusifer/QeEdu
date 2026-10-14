import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The home-screen widget was removed (Rufat, 2026-10-14). These checks keep
/// its Android pieces from coming back half-wired.
void main() {
  const android = 'android/app/src/main';

  test('the manifest declares no app widget', () {
    final manifest = File('$android/AndroidManifest.xml').readAsStringSync();
    expect(manifest, isNot(contains('android.appwidget')));
    expect(manifest, isNot(contains('QeWidgetReceiver')));
    expect(File('$android/res/xml/qe_widget_info.xml').existsSync(), isFalse);
  });

  test('no widget code, channel or Glance dependency is built', () {
    expect(
      Directory('$android/kotlin/com/qualityedify/qe_edu/widget').existsSync(),
      isFalse,
    );
    final activity = File(
      '$android/kotlin/com/qualityedify/qe_edu/MainActivity.kt',
    ).readAsStringSync();
    expect(activity, isNot(contains('qe_edu/widget')));

    final app = File('android/app/build.gradle.kts').readAsStringSync();
    final settings = File('android/settings.gradle.kts').readAsStringSync();
    for (final gone in ['glance', 'work-runtime', 'startup-runtime']) {
      expect(app, isNot(contains(gone)), reason: gone);
    }
    expect(app, isNot(contains('compose')));
    expect(settings, isNot(contains('plugin.compose')));
  });

  test('the Dart side no longer calls the widget channel', () {
    expect(
      File('lib/features/widget/data/android_widget_updater.dart').existsSync(),
      isFalse,
    );
  });
}
