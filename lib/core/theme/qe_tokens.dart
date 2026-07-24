import 'package:flutter/material.dart';

/// Spacing tokens (4-pt scale based on qc_tools)
class QeSpace {
  const QeSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Corner radii tokens
class QeRadii {
  const QeRadii._();

  /// 5px - panels, buttons, inputs, chips, segmented controls
  static const Radius rSmall = Radius.circular(5);

  /// 10px - bottom sheets (top corners), dialogs
  static const Radius rMedium = Radius.circular(10);

  /// Stadium/circular - progress rings, avatar, flame chip
  static const Radius rRound = Radius.circular(9999);
}

/// Border radius tokens
class QeBorderRadius {
  const QeBorderRadius._();

  static const BorderRadius small = BorderRadius.all(QeRadii.rSmall);
  static const BorderRadius medium = BorderRadius.all(QeRadii.rMedium);
  static const BorderRadius round = BorderRadius.all(QeRadii.rRound);

  static const BorderRadius mediumTop = BorderRadius.vertical(
    top: QeRadii.rMedium,
  );
}

/// Animation duration tokens
class QeDurations {
  const QeDurations._();

  // Standard durations
  static const Duration quick = Duration(milliseconds: 150);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration slower = Duration(milliseconds: 400);
  static const Duration extraSlow = Duration(
    milliseconds: 1200,
  ); // Skeleton pulse
  static const Duration oneShot = Duration(milliseconds: 1800); // Confetti

  // Reduced motion durations
  static const Duration reduced = Duration(milliseconds: 80);
}
