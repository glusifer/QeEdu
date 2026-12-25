import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/l10n_extension.dart';
import 'qe_state_views.dart';

/// Shows [value] once it is loaded: a spinner before that, and a message with
/// Retry when loading failed.
class QeAsyncView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  const QeAsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (_, _) => QeErrorState(
      icon: Icons.error_outline,
      title: context.l10n.couldNotLoadYourProgress,
      hint: context.l10n.yourDataIsSafeTryAgain,
      buttonLabel: context.l10n.retry,
      onButtonPressed: onRetry,
    ),
  );
}
