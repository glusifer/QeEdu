import 'package:material_ui/material_ui.dart';

import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';

class QeProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String valueText;

  const QeProgressRing({
    super.key,
    required this.progress,
    required this.valueText,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 8,
            backgroundColor: context.qeColors.qePanel,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        SizedBox(
          width: 48,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valueText,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFamily: QeFonts.mono,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
