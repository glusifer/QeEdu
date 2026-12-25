import 'package:material_ui/material_ui.dart';

import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';
import 'qe_primary_button.dart';

class QeEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  const QeEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    this.buttonLabel,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return _QeStateBase(
      icon: icon,
      title: title,
      hint: hint,
      buttonLabel: buttonLabel,
      onButtonPressed: onButtonPressed,
    );
  }
}

class QeErrorState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  const QeErrorState({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    this.buttonLabel,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return _QeStateBase(
      icon: icon,
      title: title,
      hint: hint,
      buttonLabel: buttonLabel,
      onButtonPressed: onButtonPressed,
    );
  }
}

class _QeStateBase extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  const _QeStateBase({
    required this.icon,
    required this.title,
    required this.hint,
    this.buttonLabel,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      // Scrolls when large text or a low, wide screen leaves too little room.
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          vertical: QeSpace.xxl,
          horizontal: QeSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.primary.withAlpha(102), // 40% alpha
            ),
            const SizedBox(height: QeSpace.md),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: QeSpace.sm),
            Text(
              hint,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (buttonLabel != null && onButtonPressed != null) ...[
              const SizedBox(height: QeSpace.lg),
              QePrimaryButton(label: buttonLabel!, onPressed: onButtonPressed),
            ],
          ],
        ),
      ),
    );
  }
}

class QeSkeleton extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadiusGeometry borderRadius;

  const QeSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 24.0,
    this.borderRadius = QeBorderRadius.lg,
  });

  @override
  Widget build(BuildContext context) {
    // A basic container that will pulse (animations can be added later)
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.qeColors.qePanel,
        borderRadius: borderRadius,
      ),
    );
  }
}
