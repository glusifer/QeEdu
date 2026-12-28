import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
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
    // Equal heights when one label wraps at large font sizes.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildTile(
              context,
              context.l10n.dueNow,
              dueNow.toString(),
              Icons.schedule,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildTile(
              context,
              context.l10n.newLabel,
              newAvailable.toString(),
              Icons.fiber_new,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildTile(
              context,
              context.l10n.weak,
              weakCount.toString(),
              Icons.trending_down,
              color: context.qeColors.qeWarning,
              onTap: onWeakTapped,
            ),
          ),
        ],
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

    return InkWell(
      onTap: onTap,
      borderRadius: QeBorderRadius.lg,
      child: QePanel(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: cardColor, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontFamily: QeFonts.mono,
                color: cardColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
              // Two lines, so "Due now" isn't cut to "Due n…" at large
              // font sizes.
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
