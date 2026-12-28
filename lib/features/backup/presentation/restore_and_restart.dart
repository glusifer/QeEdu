import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/media/data/media_store.dart';

/// Shows [message] over the app until [task] is done.
Future<T> runWithProgress<T>(
  BuildContext context,
  String message,
  Future<T> Function() task,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 24),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    ),
  );
  unawaited(navigator.push(route));
  try {
    return await task();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

/// Goes back to how the study data was when [copy] was made, then restarts the
/// app on it. [context] must outlive the screen that offers the undo, such as
/// the root navigator's.
Future<void> undoToSafetyCopy(BuildContext context, File copy) {
  final service = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(safetyBackupProvider);
  return _restoreAndRestart(
    context,
    context.l10n.undoing,
    () => service.restore(copy),
  );
}

/// Replaces all data with [backup], after making a safety copy, then restarts
/// the app on it.
Future<void> restoreBackup(BuildContext context, File backup) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context, rootNavigator: true);
  await _restoreAndRestart(
    context,
    context.l10n.restoring,
    () => RestoreFlow.executeRestore(
      backup,
      container.read(dbProvider),
      container.read(clockProvider),
      media: container.read(mediaStoreProvider),
      beforeSwap: container.read(safetyBackupProvider).create,
    ),
    onDone: () => _tell(
      navigator.context,
      title: navigator.context.l10n.restoreSuccessful,
      text: navigator.context.l10n.pleaseRestartTheAppToApplyTheRestoredData,
    ),
  );
}

Future<void> _restoreAndRestart(
  BuildContext context,
  String progress,
  Future<bool> Function() restore, {
  Future<void> Function()? onDone,
}) async {
  Object? error;
  await runWithProgress(context, progress, () async {
    try {
      await restore();
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;

  if (error case final RestoreException e when !e.needsRestart) {
    // Refused before anything was touched, such as a damaged file.
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.restoreFailed('$e'))));
    return;
  }
  if (error != null) {
    await _tell(context, text: context.l10n.restoreFailed('$error'));
  } else {
    await onDone?.call();
  }
  if (context.mounted) AppRestartScope.restart(context);
}

/// A message whose only way out is starting the app over.
Future<void> _tell(
  BuildContext context, {
  required String text,
  String? title,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (c) => PopScope(
    canPop: false,
    child: AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(text),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(c),
          child: Text(c.l10n.restartApp),
        ),
      ],
    ),
  ),
);
