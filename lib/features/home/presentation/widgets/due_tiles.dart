import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/large_text.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class DueTiles extends StatelessWidget {
  final int dueNow;
  final int newAvailable;
  final int weakCount;
  final VoidCallback onWeakTapped;

  const DueTiles({
    super.key,
    required this.dueNow,
    required this.newAvailable,
    required this.weakCount,
    required this.onWeakTapped,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _buildTile(
        context,
        context.l10n.dueNow,
        dueNow.toString(),
        Icons.schedule,
      ),
      _buildTile(
        context,
        context.l10n.newLabel,
        newAvailable.toString(),
        Icons.fiber_new,
      ),
      _buildTile(
        context,
        context.l10n.weak,
        weakCount.toString(),
        Icons.trending_down,
        color: context.qeColors.qeWarning,
        onTap: onWeakTapped,
      ),
    ];
    if (context.hasLargeText) {
      return Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: tiles,
      );
    }
    // Equal heights when one label wraps.
    return IntrinsicHeight(
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final tile in tiles) Expanded(child: tile)],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? color,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final cardColor = color ?? theme.colorScheme.primary;

    final number = Text(
      value,
      style: theme.textTheme.titleLarge?.copyWith(
        fontFamily: QeFonts.mono,
        color: cardColor,
        fontWeight: FontWeight.bold,
      ),
    );
    final child = context.hasLargeText
        ? Row(
            spacing: 12,
            children: [
              Icon(icon, color: cardColor, size: 24),
              Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
              number,
            ],
          )
        : Column(
            children: [
              Icon(icon, color: cardColor, size: 24),
              const SizedBox(height: 8),
              number,
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );

    return InkWell(
      onTap: onTap,
      borderRadius: QeBorderRadius.lg,
      child: QePanel(
        padding: EdgeInsets.symmetric(
          vertical: 16,
          horizontal: context.hasLargeText ? 16 : 8,
        ),
        child: child,
      ),
    );
  }
}
