import 'package:flutter/material.dart';
import '../theme/qe_tokens.dart';

class QeDividerCategory extends StatelessWidget {
  final String label;

  const QeDividerCategory({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 25,
          height: 1,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: QeSpace.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(width: QeSpace.sm),
        Container(
          width: 25,
          height: 1,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }
}
