import 'package:flutter/material.dart';

import '../theme/qe_tokens.dart';
import 'qe_panel.dart';

class QeStatTile extends StatelessWidget {
  final String value;
  final String caption;
  final IconData? icon;
  final Color? iconColor;

  const QeStatTile({
    super.key,
    required this.value,
    required this.caption,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$caption: $value',
      child: QePanel(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: iconColor),
            const SizedBox(height: QeSpace.sm),
          ],
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: QeSpace.xs),
          Text(
            caption,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      ),
    );
  }
}
