// lib/features/widget/data/android_widget_updater.dart
//
// F9-12 — Dart-side bridge that triggers an immediate Android widget refresh
// after a session completes.  On non-Android platforms this is a no-op.
//
// Architecture:
//  SessionStateNotifier (finish()) → AndroidWidgetUpdater.refresh()
//      → MethodChannel → MainActivity.kt → QeGlanceWidget().updateAll()
//
// The call is fire-and-forget (unawaited at the call site is intentional per
// §10.11 "unawaited() explicit where intended") because a widget refresh
// failure must never block the session-completion flow.

import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// Triggers an immediate qeEdu home-screen widget refresh on Android.
///
/// All methods are static; no instance is needed.
class AndroidWidgetUpdater {
  AndroidWidgetUpdater._();

  static const _channel = MethodChannel('com.qualityedify.qe_edu/widget');

  /// Ask the native side to call [QeGlanceWidget.updateAll()].
  ///
  /// Silently no-ops on non-Android platforms and on [PlatformException]
  /// (widget not installed / WorkManager not ready).
  static Future<void> refresh() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('refreshWidget');
    } on PlatformException {
      // Non-fatal — widget self-refreshes on its next 30-min WorkManager tick.
    }
  }
}
