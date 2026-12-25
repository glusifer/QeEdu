import 'package:flutter/widgets.dart';

extension LargeText on BuildContext {
  /// How much larger than normal the phone shows text.
  double get textScale => MediaQuery.textScalerOf(this).scale(16) / 16;

  /// Whether text is so large that things side by side get too little room.
  /// Layouts then stack them.
  bool get hasLargeText => textScale > 1.3;
}
