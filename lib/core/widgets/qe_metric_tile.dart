import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';

/// v2 "Deep Titanium" numeric metric card: a large mono-font value over a
/// caption, in an outlined surface-container box. Used for headline stats
/// (retention %, streak days, chapter question counts) where the emphasis
/// is on the number, not an icon (see also QeStatTile for the icon variant).
class QeMetricTile extends StatelessWidget {
  final String value;
  final String label;
  final Color? accent;

  const QeMetricTile({
    super.key,
    required this.value,
    required this.label,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: '$label: $value',
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: QeBorderRadius.lg,
        ),
        padding: const EdgeInsets.all(QeSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: QeFonts.mono,
                fontSize: 32,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: accent ?? colorScheme.primary,
              ),
            ),
            const SizedBox(height: QeSpace.xs),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
