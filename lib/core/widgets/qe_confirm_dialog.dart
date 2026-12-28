import 'package:material_ui/material_ui.dart';

import '../utils/l10n_extension.dart';
import 'qe_destructive_button.dart';
import 'qe_primary_button.dart';

class QeConfirmDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmLabel;
  final bool isDestructive;

  const QeConfirmDialog({
    super.key,
    required this.title,
    required this.content,
    required this.confirmLabel,
    this.isDestructive = false,
  });

  /// Whether the learner confirmed; false when they closed the dialog.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String content,
    required String confirmLabel,
    bool isDestructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => QeConfirmDialog(
        title: title,
        content: content,
        confirmLabel: confirmLabel,
        isDestructive: isDestructive,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        if (isDestructive)
          QeDestructiveButton(
            label: confirmLabel,
            onPressed: () => Navigator.of(context).pop(true),
          )
        else
          QePrimaryButton(
            label: confirmLabel,
            onPressed: () => Navigator.of(context).pop(true),
          ),
      ],
    );
  }
}
