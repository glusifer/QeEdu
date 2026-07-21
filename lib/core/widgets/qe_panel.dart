import 'package:flutter/material.dart';
import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';

class QePanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  const QePanel({
    super.key,
    required this.child,
    this.padding,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(QeSpace.lg),
      decoration: BoxDecoration(
        color: color ?? context.qeColors.qePanel,
        borderRadius: QeBorderRadius.small,
      ),
      child: child,
    );
  }
}
