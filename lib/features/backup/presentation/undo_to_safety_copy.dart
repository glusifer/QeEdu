import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';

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
Future<void> undoToSafetyCopy(BuildContext context, File copy) async {
  final service = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(safetyBackupProvider);

  Object? error;
  await runWithProgress(context, context.l10n.undoing, () async {
    try {
      await service.restore(copy);
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;

  if (error != null) {
    // The restore may already have closed the database, so the app restarts
    // in this case too.
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        content: Text(c.l10n.restoreFailed('$error')),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.l10n.restartApp),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
  }
  AppRestartScope.restart(context);
}
