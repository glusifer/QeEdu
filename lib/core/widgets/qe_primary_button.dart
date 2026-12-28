import 'package:material_ui/material_ui.dart';

import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';

class QePrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const QePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style:
          FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: const RoundedRectangleBorder(
              borderRadius: QeBorderRadius.round,
            ),
            minimumSize: const Size(0, 48),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ).copyWith(
            overlayColor: WidgetStateProperty.resolveWith<Color?>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.pressed)) {
                return context.qeColors.qePanelPressed;
              }
              return null;
            }),
          ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
