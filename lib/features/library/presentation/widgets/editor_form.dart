import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

/// Asks before the page closes while [hasChanges]. It is checked again when
/// one of [fields] or the page itself changes.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.fields,
    required this.hasChanges,
    required this.child,
  });

  final List<TextEditingController> fields;
  final bool Function() hasChanges;
  final Widget child;

  Future<void> _confirmLeave(BuildContext context) async {
    final l10n = context.l10n;
    final leave = await QeConfirmDialog.show(
      context,
      title: l10n.discardWordTitle,
      content: l10n.discardWordHint,
      confirmLabel: l10n.discard,
      isDestructive: true,
    );
    if (leave && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(fields),
    builder: (_, child) => PopScope(
      canPop: !hasChanges(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave(context));
      },
      child: child!,
    ),
    child: child,
  );
}

InputDecoration editorDecoration(String label) => InputDecoration(
  labelText: label,
  errorMaxLines: 3,
  border: const OutlineInputBorder(borderRadius: QeBorderRadius.lg),
);

class EditorField extends StatelessWidget {
  const EditorField({
    super.key,
    required this.controller,
    required this.label,
    required this.maxLength,
    this.focusNode,
    this.isMultiline = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final int maxLength;
  final FocusNode? focusNode;
  final bool isMultiline;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    focusNode: focusNode,
    minLines: isMultiline ? 2 : 1,
    maxLines: isMultiline ? 6 : 1,
    textInputAction: isMultiline
        ? TextInputAction.newline
        : TextInputAction.next,
    inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    decoration: editorDecoration(label),
    validator: validator,
  );
}

/// How the last save went.
typedef EditorOutcome = ({String text, bool isError});

/// The button below the page, always in reach, with the [outcome] above it: a
/// snack bar would cover the button.
class EditorSaveBar extends StatelessWidget {
  const EditorSaveBar({
    super.key,
    required this.label,
    required this.isSaving,
    required this.onSave,
    this.outcome,
  });

  final String label;
  final bool isSaving;
  final VoidCallback onSave;
  final EditorOutcome? outcome;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: QeSpace.lg,
      vertical: QeSpace.sm,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: QeSpace.sm,
      children: [
        if (outcome case final outcome?)
          Semantics(
            liveRegion: true,
            child: Text(
              outcome.text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: outcome.isError
                    ? Theme.of(context).colorScheme.error
                    : context.qeColors.qeSuccess,
              ),
            ),
          ),
        QePrimaryButton(
          label: isSaving ? context.l10n.saving : label,
          onPressed: isSaving ? null : onSave,
        ),
      ],
    ),
  );
}
