import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';

class QeBadgeChip extends StatelessWidget {
  final String label;
  final String count;

  const QeBadgeChip({super.key, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: QeBorderRadius.round,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: QeSpace.sm,
        vertical: QeSpace.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: QeSpace.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: QeSpace.xs,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: QeBorderRadius.round,
            ),
            child: Text(
              count,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
