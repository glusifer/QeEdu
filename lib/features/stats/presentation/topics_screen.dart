import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

/// S-42: Topic accuracy table per §14.6.
/// Sorted ascending by accuracy (weakest first).
/// Rows tap → question browser filtered by topic (future).
class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(statsRepositoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const QeAppBar(title: 'Topic Accuracy'),
      body: FutureBuilder<List<TopicAccuracy>>(
        future: repo.getTopicAccuracy(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final topics = snapshot.data!;

          if (topics.isEmpty) {
            return const Center(
              child: QeEmptyState(
                title: 'Insufficient data',
                hint: 'Need at least 5 reviews per topic to show accuracy.',
                icon: Icons.bar_chart,
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: topics.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final topic = topics[index];
              final pct = (topic.accuracy * 100).toStringAsFixed(0);
              final accuracyColor = topic.accuracy >= 0.8
                  ? context.qeColors.qeSuccess
                  : topic.accuracy >= 0.6
                  ? context.qeColors.qeWarning
                  : theme.colorScheme.error;

              return QePanel(
                child: Row(
                  children: [
                    // Accuracy circle
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accuracyColor.withValues(alpha: 0.15),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$pct%',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: accuracyColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.topicName,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            '${topic.reviewCount} reviews',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
