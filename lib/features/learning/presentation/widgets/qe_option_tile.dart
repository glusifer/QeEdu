import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class QeOptionTile extends StatelessWidget {
  final String text;
  final String? label;
  final String? semanticLabel;
  final bool isSelected;
  final bool isRevealed;
  final bool isCorrect;
  final VoidCallback onTap;

  const QeOptionTile({
    super.key,
    required this.text,
    this.label,
    this.semanticLabel,
    required this.isSelected,
    required this.isRevealed,
    required this.isCorrect,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // QeColors is a ThemeExtension: its values are already resolved for the
    // active brightness, so no dark/light branching is needed here.
    final success = context.qeColors.qeSuccess;
    final error = theme.colorScheme.error;
    final primary = theme.colorScheme.primary;

    Color backgroundColor = theme.colorScheme.surface;
    Color borderColor = theme.colorScheme.outlineVariant;
    Color textColor = theme.colorScheme.onSurface;

    if (isRevealed) {
      if (isCorrect) {
        backgroundColor = success.withValues(alpha: 0.1);
        borderColor = success;
      } else if (isSelected && !isCorrect) {
        backgroundColor = error.withValues(alpha: 0.1);
        borderColor = error;
      } else {
        // Not selected and not correct -> dull
        textColor = theme.colorScheme.onSurface.withValues(alpha: 0.5);
      }
    } else if (isSelected) {
      backgroundColor = primary.withValues(alpha: 0.1);
      borderColor = primary;
    }

    // After reveal the outcome is spelled out in words, not only in colour
    // and icons, for colour-blind and screen-reader users (audit U-7).
    final l10n = context.l10n;
    final String? outcome = !isRevealed
        ? null
        : isCorrect && isSelected
        ? l10n.optionYourAnswerCorrect
        : isCorrect
        ? l10n.optionCorrectAnswer
        : isSelected
        ? l10n.optionYourAnswer
        : null;
    final outcomeColor = isCorrect ? success : error;

    final base = semanticLabel ?? text;
    return Semantics(
      label: outcome == null ? base : '$base. $outcome',
      button: true,
      selected: isSelected,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Material(
          color: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: QeBorderRadius.lg,
            side: BorderSide(
              color: borderColor,
              width: isSelected || (isRevealed && isCorrect) ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isRevealed ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              child: Row(
                children: [
                  if (label != null) ...[
                    Container(
                      // Grows with the font size so the letter isn't
                      // clipped by its circle.
                      width: MediaQuery.textScalerOf(context).scale(28),
                      height: MediaQuery.textScalerOf(context).scale(28),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected || (isRevealed && isCorrect)
                            ? theme.colorScheme.surface
                            : theme.colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor),
                      ),
                      child: Text(
                        label!,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            text,
                            textDirection: contentDirection(text),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: textColor,
                            ),
                          ),
                          if (outcome != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              outcome,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: outcomeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (isRevealed && (isCorrect || isSelected))
                    const SizedBox(width: 8),
                  if (isRevealed && isCorrect)
                    Icon(Icons.check_circle, color: success)
                  else if (isRevealed && isSelected && !isCorrect)
                    Icon(Icons.cancel, color: error),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
