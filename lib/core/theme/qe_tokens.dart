import 'package:material_ui/material_ui.dart';

/// Spacing tokens (4-pt scale, unchanged by the v2 redesign).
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

/// Corner radii tokens — v2 "Deep Titanium" airy/pill scale (plan §8.4).
class QeRadii {
  const QeRadii._();

  /// 20px — panels, cards, text fields, bottom sheets/dialogs, chapter rows.
  static const Radius rLg = Radius.circular(20);

  /// 28px — HeroCard only (the largest, most expressive surface).
  static const Radius rXl = Radius.circular(28);

  /// Stadium/circular — buttons, chips, segmented controls, badges,
  /// progress rings, avatars. Same shape as "pill" in the design tokens.
  static const Radius rRound = Radius.circular(9999);
}

/// Border radius tokens.
class QeBorderRadius {
  const QeBorderRadius._();

  static const BorderRadius lg = BorderRadius.all(QeRadii.rLg);
  static const BorderRadius xl = BorderRadius.all(QeRadii.rXl);
  static const BorderRadius round = BorderRadius.all(QeRadii.rRound);

  /// Bottom-sheet top corners.
  static const BorderRadius lgTop = BorderRadius.vertical(top: QeRadii.rLg);
}

/// Font family tokens — Inter (UI/headings) + JetBrains Mono (numerics:
/// XP, retention %, streak counts, clause references). Both bundled locally
/// as variable fonts (assets/fonts/, see pubspec.yaml) — no network fetch.
class QeFonts {
  const QeFonts._();

  static const String sans = 'Inter';
  static const String mono = 'JetBrainsMono';
}

/// Animation duration tokens (unchanged by the v2 redesign — the design
/// system's motion.css uses identical values).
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

  /// Standard easing curve (design tokens: cubic-bezier(.2,0,0,1)).
  static const Curve standard = Cubic(0.2, 0, 0, 1);
}
