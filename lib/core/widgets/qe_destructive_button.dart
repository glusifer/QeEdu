import 'package:flutter/material.dart';

class QeDestructiveButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const QeDestructiveButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.error,
        foregroundColor: Theme.of(context).colorScheme.onError,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
