import 'package:material_ui/material_ui.dart';

/// Semantic colors for qeEdu — v2 "Deep Titanium" redesign (plan §8.1.1).
/// Values are constructed in qe_theme.dart per brightness.
class QeColors extends ThemeExtension<QeColors> {
  const QeColors({
    required this.qePanel,
    required this.qePanelPressed,
    required this.qeSuccess,
    required this.qeWarning,
    required this.qeStreak,
    required this.qeXp,
    required this.qeMastered,
  });

  /// The signature panel/card background.
  final Color qePanel;

  /// The pressed state for panels/buttons.
  final Color qePanelPressed;

  /// Success state (correct answers, goal met).
  final Color qeSuccess;

  /// Warning state (weak flags, warnings).
  final Color qeWarning;

  /// Streak flame.
  final Color qeStreak;

  /// XP accents.
  final Color qeXp;

  /// Mastered state/new.
  final Color qeMastered;

  @override
  QeColors copyWith({
    Color? qePanel,
    Color? qePanelPressed,
    Color? qeSuccess,
    Color? qeWarning,
    Color? qeStreak,
    Color? qeXp,
    Color? qeMastered,
  }) {
    return QeColors(
      qePanel: qePanel ?? this.qePanel,
      qePanelPressed: qePanelPressed ?? this.qePanelPressed,
      qeSuccess: qeSuccess ?? this.qeSuccess,
      qeWarning: qeWarning ?? this.qeWarning,
      qeStreak: qeStreak ?? this.qeStreak,
      qeXp: qeXp ?? this.qeXp,
      qeMastered: qeMastered ?? this.qeMastered,
    );
  }

  @override
  QeColors lerp(ThemeExtension<QeColors>? other, double t) {
    if (other is! QeColors) {
      return this;
    }
    return QeColors(
      qePanel: Color.lerp(qePanel, other.qePanel, t)!,
      qePanelPressed: Color.lerp(qePanelPressed, other.qePanelPressed, t)!,
      qeSuccess: Color.lerp(qeSuccess, other.qeSuccess, t)!,
      qeWarning: Color.lerp(qeWarning, other.qeWarning, t)!,
      qeStreak: Color.lerp(qeStreak, other.qeStreak, t)!,
      qeXp: Color.lerp(qeXp, other.qeXp, t)!,
      qeMastered: Color.lerp(qeMastered, other.qeMastered, t)!,
    );
  }
}
