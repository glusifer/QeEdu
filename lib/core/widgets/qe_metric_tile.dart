import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';
import '../utils/large_text.dart';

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
            // One line: a number broken in two reads as two numbers.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: QeFonts.mono,
                  fontSize: 32,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: accent ?? colorScheme.primary,
                ),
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

/// [tiles] side by side in equal columns: two on a phone, four where there is
/// room, one when the text is large. A row is as tall as its tallest tile.
class QeMetricGrid extends StatelessWidget {
  final List<Widget> tiles;

  const QeMetricGrid({super.key, required this.tiles});

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final perTile = context.hasLargeText ? 110 * context.textScale : 150;
      final columns = switch (constraints.maxWidth ~/ perTile) {
        >= 4 => 4,
        >= 2 => 2,
        _ => 1,
      };
      return Column(
        spacing: _gap,
        children: [
          for (var i = 0; i < tiles.length; i += columns)
            IntrinsicHeight(
              child: Row(
                spacing: _gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + columns; j++)
                    Expanded(
                      child: j < tiles.length ? tiles[j] : const SizedBox(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
