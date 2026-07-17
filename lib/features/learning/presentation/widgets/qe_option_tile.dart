import 'package:flutter/material.dart';
import 'package:qe_edu/core/theme/qe_colors.dart';

class QeOptionTile extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isRevealed;
  final bool isCorrect;
  final VoidCallback onTap;

  const QeOptionTile({
    super.key,
    required this.text,
    required this.isSelected,
    required this.isRevealed,
    required this.isCorrect,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color backgroundColor = theme.colorScheme.surface;
    Color borderColor = theme.colorScheme.outlineVariant;
    Color textColor = theme.colorScheme.onSurface;

    if (isRevealed) {
      if (isCorrect) {
        backgroundColor = isDark ? QeColors.successDark.withValues(alpha: 0.1) : QeColors.successLight.withValues(alpha: 0.1);
        borderColor = isDark ? QeColors.successDark : QeColors.successLight;
      } else if (isSelected && !isCorrect) {
        backgroundColor = isDark ? QeColors.errorDark.withValues(alpha: 0.1) : QeColors.errorLight.withValues(alpha: 0.1);
        borderColor = isDark ? QeColors.errorDark : QeColors.errorLight;
      } else {
        // Not selected and not correct -> dull
        textColor = theme.colorScheme.onSurface.withValues(alpha: 0.5);
      }
    } else if (isSelected) {
      backgroundColor = isDark ? QeColors.primaryDark.withValues(alpha: 0.1) : QeColors.primaryLight.withValues(alpha: 0.1);
      borderColor = isDark ? QeColors.primaryDark : QeColors.primaryLight;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor, width: isSelected || (isRevealed && isCorrect) ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isRevealed ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
                  ),
                ),
                if (isRevealed && isCorrect)
                  Icon(Icons.check_circle, color: isDark ? QeColors.successDark : QeColors.successLight)
                else if (isRevealed && isSelected && !isCorrect)
                  Icon(Icons.cancel, color: isDark ? QeColors.errorDark : QeColors.errorLight)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
