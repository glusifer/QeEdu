import 'package:material_ui/material_ui.dart';

import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';

/// v2 "Deep Titanium" streak pill: flame icon + day count, with a soft
/// glow in the streak color, and an optional freeze-count segment.
class QeStreakBadge extends StatelessWidget {
  final int days;
  final int? freezes;

  const QeStreakBadge({super.key, required this.days, this.freezes});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final streakColor = context.qeColors.qeStreak;
    final active = days > 0;

    // It sits in the app bar, which has a fixed height.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: QeBorderRadius.round,
          border: Border.all(color: colorScheme.outlineVariant),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: streakColor.withValues(alpha: 0.35),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: QeSpace.lg,
          vertical: QeSpace.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department,
              size: 18,
              color: active ? streakColor : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: QeSpace.sm),
            Text(
              '$days',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFamily: QeFonts.mono,
                fontWeight: FontWeight.w700,
                color: active ? streakColor : colorScheme.onSurfaceVariant,
              ),
            ),
            if (freezes != null) ...[
              const SizedBox(width: QeSpace.sm),
              Container(
                height: 16,
                width: 1,
                color: colorScheme.outlineVariant,
              ),
              const SizedBox(width: QeSpace.sm),
              Icon(
                Icons.ac_unit,
                size: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 3),
              Text(
                '$freezes',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
