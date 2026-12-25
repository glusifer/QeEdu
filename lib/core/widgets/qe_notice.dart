import 'package:material_ui/material_ui.dart';

import '../utils/large_text.dart';
import 'qe_panel.dart';

/// A panel with something to know and the button to act on it. The button
/// moves below the text when the text is large.
class QeNotice extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color? color;
  final Widget text;
  final Widget action;

  const QeNotice({
    super.key,
    required this.icon,
    required this.iconColor,
    this.color,
    required this.text,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final message = Row(
      spacing: 16,
      children: [
        Icon(icon, color: iconColor, size: 32),
        Expanded(child: text),
      ],
    );
    return QePanel(
      color: color,
      child: context.hasLargeText
          ? Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [message, action],
            )
          : Row(
              spacing: 8,
              children: [
                Expanded(child: message),
                action,
              ],
            ),
    );
  }
}
