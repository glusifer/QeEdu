import 'package:flutter/material.dart';
import 'qe_colors.dart';

/// App theme defined per §8.1.
class QeTheme {
  const QeTheme._();

  static const Color qeSeed = Color(0xFF673AB7); // Material deepPurple 500

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: qeSeed,
      brightness: Brightness.light,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: 'Roboto', // §8.1 defaults to Roboto
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      extensions: [
        QeColors(
          qePanel: colorScheme.primaryContainer,
          qePanelPressed: colorScheme.primary.withAlpha(51), // 20% alpha
          qeSuccess: const Color(0xFF2E7D32),
          qeWarning: const Color(0xFFB26A00),
          qeStreak: const Color(0xFFE64A19),
          qeXp: const Color(0xFFF9A825),
          qeMastered: const Color(0xFF00796B),
        ),
      ],
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: qeSeed,
      brightness: Brightness.dark,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      extensions: [
        QeColors(
          // qePanel: primary @ 30% alpha over surface (dark)
          // Simplified to a flat color approximation or composed:
          qePanel: Color.alphaBlend(
            colorScheme.primary.withAlpha(76), // 30% alpha
            colorScheme.surface,
          ),
          qePanelPressed: colorScheme.primary.withAlpha(127), // 50% alpha
          qeSuccess: const Color(0xFF4CAF50),
          qeWarning: const Color(0xFFFFB300),
          qeStreak: const Color(0xFFFF7043),
          qeXp: const Color(0xFFFFD54F),
          qeMastered: const Color(0xFF26A69A),
        ),
      ],
    );
  }
}

/// Helper extension to easily access QeColors from BuildContext
extension QeThemeExtension on BuildContext {
  QeColors get qeColors => Theme.of(this).extension<QeColors>()!;
}
