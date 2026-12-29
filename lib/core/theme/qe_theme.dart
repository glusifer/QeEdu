import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'qe_colors.dart';
import 'qe_tokens.dart';

/// App theme — v2 "Deep Titanium" Expressive redesign (plan §8, v1.3.0).
///
/// Both ColorSchemes are hand-authored (not `ColorScheme.fromSeed`): the
/// dark scheme's role values come directly from the design system's
/// `tokens/colors.css` `[data-theme="dark"]` block; the light scheme has no
/// source spec (the design brief only defined a dark identity) and is
/// derived here using the same hue relationships, darkened/adjusted for
/// AA contrast on light surfaces — analogous to how the original theme's
/// light mode was computed rather than pixel-sampled.
class QeTheme {
  const QeTheme._();

  // Dark — "Deep Titanium" (primary/default identity).
  static const Color _darkPrimary = Color(0xFF00E5FF); // Electric Cyan
  static const Color _darkOnPrimary = Color(0xFF00363D);
  static const Color _darkPrimaryContainer = Color(0xFF1B4650);
  static const Color _darkOnPrimaryContainer = Color(0xFFB8F5FF);
  static const Color _darkSecondary = Color(0xFF9EA6B4);
  static const Color _darkOnSecondary = Color(0xFF17242B);
  static const Color _darkSecondaryContainer = Color(0xFF242930);
  static const Color _darkOnSecondaryContainer = Color(0xFFF4F6F8);
  static const Color _darkTertiary = Color(0xFF00E676); // Emerald
  static const Color _darkOnTertiary = Color(0xFF00391C);
  static const Color _darkTertiaryContainer = Color(0xFF00522B);
  static const Color _darkOnTertiaryContainer = Color(0xFF6DFFA8);
  static const Color _darkError = Color(0xFFFF5252);
  static const Color _darkOnError = Color(0xFF3D0A0A);
  static const Color _darkErrorContainer = Color(0xFF5C1414);
  static const Color _darkOnErrorContainer = Color(0xFFFFDAD6);
  static const Color _darkSurface = Color(0xFF121417);
  static const Color _darkOnSurface = Color(0xFFF4F6F8);
  static const Color _darkOnSurfaceVariant = Color(0xFF9EA6B4);
  static const Color _darkOutline = Color(0xFF3A4048);
  static const Color _darkOutlineVariant = Color(0xFF242930);
  static const Color _darkSurfaceContainerLowest = Color(0xFF121417);
  static const Color _darkSurfaceContainerLow = Color(0xFF171A1E);
  static const Color _darkSurfaceContainer = Color(0xFF1B1E23);
  static const Color _darkSurfaceContainerHigh = Color(0xFF242930);
  static const Color _darkSurfaceContainerHighest = Color(0xFF2C323B);

  // Light — derived complement (no source spec; see class doc).
  static const Color _lightPrimary = Color(0xFF006874);
  static const Color _lightOnPrimary = Color(0xFFFFFFFF);
  static const Color _lightPrimaryContainer = Color(0xFF97F0FF);
  static const Color _lightOnPrimaryContainer = Color(0xFF001F24);
  static const Color _lightSecondary = Color(0xFF4A6267);
  static const Color _lightOnSecondary = Color(0xFFFFFFFF);
  static const Color _lightSecondaryContainer = Color(0xFFCDE7EC);
  static const Color _lightOnSecondaryContainer = Color(0xFF051F23);
  static const Color _lightTertiary = Color(0xFF12805A);
  static const Color _lightOnTertiary = Color(0xFFFFFFFF);
  static const Color _lightTertiaryContainer = Color(0xFF9AF6C9);
  static const Color _lightOnTertiaryContainer = Color(0xFF00210F);
  static const Color _lightError = Color(0xFFBA1A1A);
  static const Color _lightOnError = Color(0xFFFFFFFF);
  static const Color _lightErrorContainer = Color(0xFFFFDAD6);
  static const Color _lightOnErrorContainer = Color(0xFF410002);
  static const Color _lightSurface = Color(0xFFFAFDFE);
  static const Color _lightOnSurface = Color(0xFF121417);
  static const Color _lightOnSurfaceVariant = Color(0xFF45505A);
  static const Color _lightOutline = Color(0xFF71818B);
  static const Color _lightOutlineVariant = Color(0xFFC2CDD1);
  static const Color _lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color _lightSurfaceContainerLow = Color(0xFFF4F8F9);
  static const Color _lightSurfaceContainer = Color(0xFFEEF4F5);
  static const Color _lightSurfaceContainerHigh = Color(0xFFE3EBEC);
  static const Color _lightSurfaceContainerHighest = Color(0xFFD8E3E5);

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: _lightOnPrimary,
      primaryContainer: _lightPrimaryContainer,
      onPrimaryContainer: _lightOnPrimaryContainer,
      secondary: _lightSecondary,
      onSecondary: _lightOnSecondary,
      secondaryContainer: _lightSecondaryContainer,
      onSecondaryContainer: _lightOnSecondaryContainer,
      tertiary: _lightTertiary,
      onTertiary: _lightOnTertiary,
      tertiaryContainer: _lightTertiaryContainer,
      onTertiaryContainer: _lightOnTertiaryContainer,
      error: _lightError,
      onError: _lightOnError,
      errorContainer: _lightErrorContainer,
      onErrorContainer: _lightOnErrorContainer,
      surface: _lightSurface,
      onSurface: _lightOnSurface,
      surfaceContainerLowest: _lightSurfaceContainerLowest,
      surfaceContainerLow: _lightSurfaceContainerLow,
      surfaceContainer: _lightSurfaceContainer,
      surfaceContainerHigh: _lightSurfaceContainerHigh,
      surfaceContainerHighest: _lightSurfaceContainerHighest,
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: _lightOutline,
      outlineVariant: _lightOutlineVariant,
      surfaceTint: _lightPrimary,
    );

    return _build(
      colorScheme,
      QeColors(
        qePanel: _lightSurfaceContainer,
        qePanelPressed: _lightPrimary.withValues(alpha: 0.14),
        qeSuccess: const Color(0xFF0A6B47),
        qeWarning: const Color(0xFF8F4A00),
        qeStreak: const Color(0xFFB34700),
        qeXp: _lightPrimary,
        qeMastered: const Color(0xFF0A6B47),
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: _darkOnPrimary,
      primaryContainer: _darkPrimaryContainer,
      onPrimaryContainer: _darkOnPrimaryContainer,
      secondary: _darkSecondary,
      onSecondary: _darkOnSecondary,
      secondaryContainer: _darkSecondaryContainer,
      onSecondaryContainer: _darkOnSecondaryContainer,
      tertiary: _darkTertiary,
      onTertiary: _darkOnTertiary,
      tertiaryContainer: _darkTertiaryContainer,
      onTertiaryContainer: _darkOnTertiaryContainer,
      error: _darkError,
      onError: _darkOnError,
      errorContainer: _darkErrorContainer,
      onErrorContainer: _darkOnErrorContainer,
      surface: _darkSurface,
      onSurface: _darkOnSurface,
      surfaceContainerLowest: _darkSurfaceContainerLowest,
      surfaceContainerLow: _darkSurfaceContainerLow,
      surfaceContainer: _darkSurfaceContainer,
      surfaceContainerHigh: _darkSurfaceContainerHigh,
      surfaceContainerHighest: _darkSurfaceContainerHighest,
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: _darkOutline,
      outlineVariant: _darkOutlineVariant,
      surfaceTint: _darkPrimary,
    );

    return _build(
      colorScheme,
      QeColors(
        qePanel: _darkSurfaceContainer,
        qePanelPressed: _darkPrimary.withValues(alpha: 0.16),
        qeSuccess: const Color(0xFF00E676),
        qeWarning: const Color(0xFFFF9100),
        qeStreak: const Color(0xFFFF6D00),
        qeXp: _darkPrimary,
        qeMastered: const Color(0xFF00E676),
      ),
    );
  }

  /// [color] for a control that is off; Material's own colours otherwise.
  static WidgetStateProperty<Color?> _whenOff(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ||
                states.contains(WidgetState.disabled)
            ? null
            : color,
      );

  static ThemeData _build(ColorScheme colorScheme, QeColors qeColors) {
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: QeFonts.sans,
      scaffoldBackgroundColor: colorScheme.surface,
      // The dark outline colour suits dividers; a switched-off switch drawn
      // in it all but disappears.
      switchTheme: colorScheme.brightness == Brightness.dark
          ? SwitchThemeData(
              thumbColor: _whenOff(colorScheme.onSurfaceVariant),
              trackOutlineColor: _whenOff(colorScheme.onSurfaceVariant),
            )
          : null,
      // v2: flat header, no colored bar, left-aligned title (plan §8.6).
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // The bar is transparent, so Flutter can't infer the status-bar
        // icon colour from it and picks light icons: invisible on the light
        // theme. Set it from the scheme instead.
        systemOverlayStyle: colorScheme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
              )
            : SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              ),
      ),
      extensions: [qeColors],
    );
  }
}

/// Helper extension to easily access QeColors from BuildContext
extension QeThemeExtension on BuildContext {
  QeColors get qeColors => Theme.of(this).extension<QeColors>()!;
}
