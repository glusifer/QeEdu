import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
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
          return const Scaffold(
            appBar: QeAppBar(title: 'Session Summary'),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: const QeAppBar(title: 'Session Summary'),
            body: Center(child: Text('Error: ${snapshot.error}')),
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
