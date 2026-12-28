import 'package:material_ui/material_ui.dart';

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

  @override
  bool updateShouldNotify(QeMotion oldWidget) =>
      reduceMotion != oldWidget.reduceMotion;
}
