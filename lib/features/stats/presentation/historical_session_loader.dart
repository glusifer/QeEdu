import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/presentation/session_summary_screen.dart';
import 'package:qe_edu/features/stats/presentation/providers/session_history_provider.dart';

class HistoricalSessionLoader extends ConsumerWidget {
  final Session session;
  const HistoricalSessionLoader({super.key, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(sessionHistoryRepositoryProvider);

    return FutureBuilder(
      future: repo.getSessionReviewItems(session.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: QeAppBar(title: context.l10n.sessionSummary),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: QeAppBar(title: context.l10n.sessionSummary),
            body: Center(
              child: Text(
                context.l10n.errorWithDetails(snapshot.error.toString()),
              ),
            ),
          );
        }

        final items = snapshot.data ?? [];

        return SessionSummaryScreen(
          totalQuestions: session.plannedCount > 0
              ? session.plannedCount
              : session.answeredCount,
          correctAnswers: session.correctCount,
          finalXp: session.xpEarned,
          currentStreak: 0, // Not available for historical
          previousXp: 0, // Avoid calculating previous XP historically
          userResponses: items,
          isSingleRun: true, // enables question review list for history
        );
      },
    );
  }
}
