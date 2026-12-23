import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';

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
        shape: const RoundedRectangleBorder(borderRadius: QeBorderRadius.round),
        minimumSize: const Size(0, 48),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
