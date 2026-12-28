import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/shortcuts.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final SessionArgs args;

  const SessionScreen({super.key, required this.args});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  late final AppLifecycleListener _lifecycle;

  SessionArgs get args => widget.args;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(sessionStateProvider(args).notifier).pauseTimer(),
      onShow: () => ref.read(sessionStateProvider(args).notifier).resumeTimer(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Back to where the session was opened from, or Home when it was opened
  /// from a reminder, the widget or a link and is the only route.
  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/${QeRoutes.home}');
    }
  }

  /// D-01 (plan §6.12): confirm leaving; graded answers are already saved.
  Future<void> _confirmClose(BuildContext context) async {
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

  /// Moves on, or says that the answer couldn't be saved (a full phone, for
  /// example) and offers to try again.
  Future<void> _next() async {
    try {
      await ref.read(sessionStateProvider(args).notifier).answer();
    } catch (e) {
      debugPrint('Saving the answer failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.answerNotSaved),
            action: SnackBarAction(
              label: context.l10n.retry,
              onPressed: () => unawaited(_next()),
            ),
          ),
        );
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
  Widget build(BuildContext context) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.noScheduledReviews,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.allScheduledReviewsDone,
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
                  label: Text(context.l10n.startExtraPractice),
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
        if (!didPop) _confirmClose(context);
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
                _confirmClose(context);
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
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => _confirmClose(context),
              ),
              actions: [
                if (state.status == SessionStatus.revealed)
                  Consumer(
                    builder: (context, ref, _) {
                      final isStarred = ref.watch(
                        isStarredProvider(question.id),
                      );
                      return IconButton(
                        icon: Icon(
                          isStarred ? Icons.star : Icons.star_border,
                          color: isStarred
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                        tooltip: isStarred
                            ? context.l10n.removeFromStarred
                            : context.l10n.addToStarred,
                        onPressed: () => ref
                            .read(collectionsRepositoryProvider)
                            .toggleStarred(question.id),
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
                  _SessionCounts(
                    learned: state.learnedCount,
                    total: state.totalQuestions,
                    toRepeat: state.retryCount,
                  ),
                ],
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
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
                    onNext: () => unawaited(_next()),
                    onWatching: (watching) => watching
                        ? notifier.pauseTimer(PauseReason.media)
                        : notifier.resumeTimer(PauseReason.media),
                    onListening: (listening) => listening
                        ? notifier.pauseTimer(PauseReason.speech)
                        : notifier.resumeTimer(PauseReason.speech),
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

/// "12 / 20 · 3 to repeat": one line under the progress bar, so the header
/// stays readable at large font sizes (audit U-9).
class _SessionCounts extends StatelessWidget {
  final int learned;
  final int total;
  final int toRepeat;

  const _SessionCounts({
    required this.learned,
    required this.total,
    required this.toRepeat,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Text.rich(
      TextSpan(
        children: [
          // Isolated left-to-right, so "0 / 10" doesn't read "10 / 0" in
          // Arabic.
          TextSpan(
            text: '\u2066${l10n.sessionLearnedOfTotal(learned, total)}\u2069',
          ),
          if (toRepeat > 0) ...[
            const TextSpan(text: ' · '),
            TextSpan(
              text: l10n.sessionToRepeat(toRepeat),
              style: TextStyle(color: context.qeColors.qeWarning),
            ),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium,
    );
  }
}
