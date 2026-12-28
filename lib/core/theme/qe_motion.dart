import 'package:material_ui/material_ui.dart';

import 'qe_tokens.dart';

/// Helper to handle animations respecting the user's reduce-motion preference.
/// All widgets should use this instead of MediaQuery directly.
class QeMotion extends InheritedWidget {
  const QeMotion({super.key, required this.reduceMotion, required super.child});

  /// True if reduce-motion is enabled (via OS or app settings)
  final bool reduceMotion;

  static QeMotion of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<QeMotion>();
    assert(result != null, 'No QeMotion found in context');
    return result!;
  }

  /// Returns the appropriate duration for the given animation type.
  /// If reduceMotion is true, returns Duration.zero for skipped animations,
  /// or QeDurations.reduced (80ms) for shortened fades.
  Duration getDuration(QeAnimationType type) {
    if (reduceMotion) {
      switch (type) {
        case QeAnimationType.listEntrance:
        case QeAnimationType
            .routeTransition: // Special handling usually, but mapped
        case QeAnimationType.streakPulse:
        case QeAnimationType.confetti:
          return Duration.zero; // Skipped entirely
        case QeAnimationType.answerReveal:
        case QeAnimationType.progressRing:
        case QeAnimationType.expansion:
          return QeDurations.reduced; // Shortened to 80ms fade
      }
    }

    // Normal durations
    switch (type) {
      case QeAnimationType.listEntrance:
        return QeDurations.normal; // Base duration, index staggered in widget
      case QeAnimationType.answerReveal:
        return QeDurations.medium;
      case QeAnimationType.routeTransition:
        return QeDurations.normal;
      case QeAnimationType.progressRing:
        return QeDurations.slower;
      case QeAnimationType.streakPulse:
        return QeDurations.slow;
      case QeAnimationType.confetti:
        return QeDurations.oneShot;
      case QeAnimationType.expansion:
        return QeDurations.fast;
    }
  }

  @override
  bool updateShouldNotify(QeMotion oldWidget) =>
      reduceMotion != oldWidget.reduceMotion;
}

enum QeAnimationType {
  /// MO-1: List entrance (Home cards, Library, Stats tiles)
  listEntrance,

  /// MO-2: Answer reveal (option recolor, explanation slide up)
  answerReveal,

  /// MO-3 & MO-7: Question->question or Route transitions
  routeTransition,

  /// MO-4: Progress ring/bars
  progressRing,

  /// MO-5: Streak day-complete pulse
  streakPulse,

  /// MO-6: Celebration confetti
  confetti,

  /// MO-8: Expansion (QeExpansionCard, report sections)
  expansion,
}
