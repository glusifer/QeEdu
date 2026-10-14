import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/shortcuts.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';

class SessionScreen extends ConsumerWidget {
  final SessionArgs args;

  const SessionScreen({super.key, required this.args});

  /// Back to where the session was opened from, or Home when it was opened
  /// from a reminder, the widget or a link and is the only route.
  static void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/${QeRoutes.home}');
    }
  }

  /// D-01 (plan §6.12): confirm leaving; graded answers are already saved.
  Future<void> _confirmClose(BuildContext context, WidgetRef ref) async {
    final state = ref.read(sessionStateProvider(args));
    if (state.answeredCount == 0) {
      await ref.read(sessionStateProvider(args).notifier).abandon();
      if (context.mounted) _leave(context);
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
      if (context.mounted) _leave(context);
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
        'userResponses': state.userResponses,
        'isSingleRun': state.isSingleRun,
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

    if (state.status == SessionStatus.abandoned) {
      return const Scaffold(body: SizedBox.shrink());
    }

    if (state.status == SessionStatus.finished) {
      // Empty-queue start (nothing due): allow launching extra practice or returning home.
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.allCaughtUp)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  'No scheduled reviews',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'You have completed all scheduled SRS reviews.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    context.pushReplacement(
                      '/session',
                      extra: {
                        'mode': 'custom',
                        'limit': 20,
                        'includeNew': true,
                      },
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Extra Practice'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _leave(context),
                  child: Text(context.l10n.backToHome),
                ),
              ],
            ),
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
              actions: [
                if (state.status == SessionStatus.revealed)
                  Consumer(
                    builder: (context, ref, _) {
                      final isStarred =
                          ref
                              .watch(isStarredProvider(question.id))
                              .valueOrNull ??
                          false;
                      return IconButton(
                        icon: Icon(
                          isStarred ? Icons.star : Icons.star_border,
                          color: isStarred
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                        tooltip: isStarred
                            ? 'Remove from Starred'
                            : 'Add to Starred',
                        onPressed: () async {
                          await ref
                              .read(collectionsRepositoryProvider)
                              .toggleStarred(question.id);
                          ref.invalidate(isStarredProvider(question.id));
                        },
                      );
                    },
                  ),
              ],
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: state.progress,
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MetricChip(
                          icon: Icons.assignment_outlined,
                          label: 'Total',
                          value: state.totalQuestions,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 6),
                        _MetricChip(
                          icon: Icons.check_circle_outline,
                          label: 'Learned',
                          value: state.learnedCount,
                          backgroundColor: context.qeColors.qeSuccess
                              .withValues(alpha: 0.15),
                          foregroundColor: context.qeColors.qeSuccess,
                        ),
                        const SizedBox(width: 6),
                        _MetricChip(
                          icon: Icons.replay,
                          label: 'To Repeat',
                          value: state.retryCount,
                          backgroundColor: context.qeColors.qeWarning
                              .withValues(alpha: 0.15),
                          foregroundColor: context.qeColors.qeWarning,
                        ),
                      ],
                    ),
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
                      key: ValueKey(state.currentIndex),
                      question: question,
                      sessionId: notifier.sessionId ?? 0,
                      position: state.currentIndex,
                      isRevealed: state.status == SessionStatus.revealed,
                      isSaving: state.isSaving,
                      onReveal: (isCorrect, selectedIndices) {
                        unawaited(
                          notifier.reveal(
                            isCorrect,
                            selectedIndices: selectedIndices,
                          ),
                        );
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

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color backgroundColor;
  final Color foregroundColor;

  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foregroundColor),
          const SizedBox(width: 3),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
