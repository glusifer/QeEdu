import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/theme/qe_colors.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';

void main() {
  group('QeTheme', () {
    test('lightTheme has correct brightness and uses Material 3', () {
      final theme = QeTheme.lightTheme;
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
      
      final qeColors = theme.extension<QeColors>();
      expect(qeColors, isNotNull);
      expect(qeColors!.qeSuccess, const Color(0xFF2E7D32));
    });

    test('darkTheme has correct brightness and uses Material 3', () {
      final theme = QeTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);

      final qeColors = theme.extension<QeColors>();
      expect(qeColors, isNotNull);
      expect(qeColors!.qeSuccess, const Color(0xFF4CAF50));
    });
  });
}
