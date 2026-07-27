import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/presentation/providers/session_history_provider.dart';

class SessionsHistoryScreen extends ConsumerWidget {
  const SessionsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionHistoryProvider);

    return Scaffold(
      appBar: const QeAppBar(title: 'Sessions History'),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(child: Text('No completed sessions yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              final dt = DateTime.fromMillisecondsSinceEpoch(session.startedAt);
              final dateStr = DateFormat.yMMMd().add_jm().format(dt);

              final accuracy = session.answeredCount > 0
                  ? (session.correctCount / session.answeredCount * 100)
                        .toStringAsFixed(1)
                  : '0.0';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(dateStr),
                  subtitle: Text('Mode: ${session.mode}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${session.correctCount}/${session.answeredCount} ($accuracy%)',
                        style: TextStyle(
                          color: context.qeColors.qeSuccess,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('+${session.xpEarned} XP'),
                    ],
                  ),
                  onTap: () {
                    context.push(
                      '/stats/sessions/${session.id}',
                      extra: session,
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
