import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/utils/shortcuts.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class SessionScreen extends ConsumerWidget {
  final SessionArgs args;

  const SessionScreen({super.key, required this.args});

  /// D-01 (plan §6.12): confirm leaving; graded answers are already saved.
  Future<void> _confirmClose(BuildContext context, WidgetRef ref) async {
    final state = ref.read(sessionStateProvider(args));
    if (state.answeredCount == 0) {
      await ref.read(sessionStateProvider(args).notifier).abandon();
      if (context.mounted) context.pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.leaveSession),
        content: Text(context.l10n.progressOnAnsweredQuestionsIsSaved),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.keepLearning),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.leave),
          ),
        ],
      ),
    );
    if (leave == true) {
      await ref.read(sessionStateProvider(args).notifier).abandon();
      if (context.mounted) context.pop();
    }
  }

  void _goToSummary(BuildContext context, SessionState state) {
    context.pushReplacementNamed(
      QeRoutes.sessionSummary,
      extra: {
        'totalQuestions': state.answeredCount,
        'correctAnswers': state.correctCount,
        'finalXp': state.finalXp,
        'currentStreak': state.streakAtStart,
        'previousXp': state.xpTotalBefore,
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionStateProvider(args));
    final notifier = ref.read(sessionStateProvider(args).notifier);

    // Navigate to S-31 once the run finishes (with at least one answer).
    ref.listen(sessionStateProvider(args), (prev, next) {
      if (prev?.status != SessionStatus.finished &&
          next.status == SessionStatus.finished &&
          next.answeredCount > 0) {
        _goToSummary(context, next);
      }
    });

    if (state.status == SessionStatus.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.status == SessionStatus.finished) {
      // Empty-queue start (nothing due): no summary to show.
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.allCaughtUp)),
        body: Center(
          child: FilledButton(
            onPressed: () => context.pop(),
            child: Text(context.l10n.backToHome),
          ),
        ),
      );
    }

    final question = state.currentQuestion;
    if (question == null) {
      return Scaffold(
        body: Center(child: Text(context.l10n.errorNoQuestionFound)),
      );
    }

    final progress = (state.currentIndex) / state.queue.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmClose(context, ref);
      },
      child: Shortcuts(
        shortcuts: <ShortcutActivator, Intent>{
          LogicalKeySet(LogicalKeyboardKey.escape): const CloseSessionIntent(),
          LogicalKeySet(LogicalKeyboardKey.keyF): const ToggleWeakIntent(),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            CloseSessionIntent: CallbackAction<CloseSessionIntent>(
              onInvoke: (intent) {
                _confirmClose(context, ref);
                return null;
              },
            ),
            ToggleWeakIntent: CallbackAction<ToggleWeakIntent>(
              onInvoke: (intent) {
                notifier.toggleWeakFlag();
                return null;
              },
            ),
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _confirmClose(context, ref),
              ),
              title: Column(
                children: [
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 4),
                  Text(
                    '${state.currentIndex + 1} / ${state.queue.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: QuestionCard(
                      question: question,
                      isRevealed: state.status == SessionStatus.revealed,
                      onReveal: (isCorrect) {
                        notifier.reveal(isCorrect);
                      },
                      onNext: () {
                        notifier.answer();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
