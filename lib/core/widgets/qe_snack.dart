import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';

class QeSnack {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    SnackBarAction? action,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final double? snackBarWidth = screenWidth > 600 ? 600 : null;

    final snackBar = SnackBar(
      content: Text(
        message,
        style: TextStyle(
          color: isError ? colorScheme.onError : colorScheme.onInverseSurface,
        ),
      ),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: QeBorderRadius.lg),
      backgroundColor: isError ? colorScheme.error : colorScheme.inverseSurface,
      width: snackBarWidth,
      margin: snackBarWidth == null ? const EdgeInsets.all(QeSpace.lg) : null,
      action: action,
      // Long enough to read and reach the action, but it does go away.
      duration: Duration(seconds: action == null ? 4 : 10),
      persist: false,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}
