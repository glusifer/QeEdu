import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
      // v2 "Deep Titanium" light complement (docs/qeEdu_initial_plan.md §8).
      expect(qeColors!.qeSuccess, const Color(0xFF0A6B47));
    });

    test('darkTheme has correct brightness and uses Material 3', () {
      final theme = QeTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);

      final qeColors = theme.extension<QeColors>();
      expect(qeColors, isNotNull);
      // v2 "Deep Titanium" dark identity (Emerald success).
      expect(qeColors!.qeSuccess, const Color(0xFF00E676));
    });

    test('status-bar icons contrast with each theme', () {
      expect(
        QeTheme
            .lightTheme
            .appBarTheme
            .systemOverlayStyle
            ?.statusBarIconBrightness,
        Brightness.dark,
      );
      expect(
        QeTheme
            .darkTheme
            .appBarTheme
            .systemOverlayStyle
            ?.statusBarIconBrightness,
        Brightness.light,
      );
    });

    test('a switched-off switch can be told from its background', () {
      double contrast(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return (max(x, y) + 0.05) / (min(x, y) + 0.05);
      }

      for (final theme in [QeTheme.lightTheme, QeTheme.darkTheme]) {
        final scheme = theme.colorScheme;
        // Material draws both in the outline colour unless told otherwise.
        final thumb = theme.switchTheme.thumbColor?.resolve({});
        final border = theme.switchTheme.trackOutlineColor?.resolve({});
        expect(
          contrast(thumb ?? scheme.outline, scheme.surfaceContainerHighest),
          greaterThanOrEqualTo(3),
          reason: 'knob on its track, ${theme.brightness}',
        );
        for (final surface in [scheme.surface, scheme.surfaceContainerLow]) {
          expect(
            contrast(border ?? scheme.outline, surface),
            greaterThanOrEqualTo(3),
            reason: 'border on the page, ${theme.brightness}',
          );
        }
      }
    });
  });
}
