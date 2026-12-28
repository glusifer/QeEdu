import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/presentation/session_summary_screen.dart';
import 'package:qe_edu/features/stats/presentation/providers/session_history_provider.dart';

final _sessionAnswersProvider = FutureProvider.autoDispose
    .family<List<QuestionReviewItem>, int>(
      (ref, sessionId) => ref
          .watch(sessionHistoryRepositoryProvider)
          .getSessionReviewItems(sessionId),
    );

class HistoricalSessionLoader extends ConsumerWidget {
  final Session session;
  const HistoricalSessionLoader({super.key, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(_sessionAnswersProvider(session.id));
    if (!answers.hasValue) {
      return Scaffold(
        appBar: QeAppBar(title: context.l10n.sessionSummary),
        body: QeAsyncView(
          value: answers,
          onRetry: () => ref.invalidate(_sessionAnswersProvider(session.id)),
          builder: (_) => const SizedBox.shrink(),
        ),
      );
    }
    return SessionSummaryScreen(
      // Repeats count as answers, so plannedCount can be lower than
      // correctCount.
      totalQuestions: session.answeredCount,
      correctAnswers: session.correctCount,
      finalXp: session.xpEarned,
      currentStreak: 0, // Not available for historical
      userResponses: answers.requireValue,
      isSingleRun: true, // enables question review list for history
    );
  }
}
