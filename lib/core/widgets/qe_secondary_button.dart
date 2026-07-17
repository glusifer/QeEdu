import 'package:flutter/material.dart';
import '../theme/qe_tokens.dart';

class QeSecondaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const QeSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.primary,
        side: BorderSide(color: Theme.of(context).colorScheme.primary),
        shape: const RoundedRectangleBorder(
          borderRadius: QeBorderRadius.small,
        ),
        minimumSize: const Size(0, 48),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
