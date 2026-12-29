import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

final _topicAccuracyProvider = FutureProvider.autoDispose<List<TopicAccuracy>>(
  (ref) => ref.watch(statsRepositoryProvider).getTopicAccuracy(),
);

/// S-42: Topic accuracy table per §14.6.
/// Sorted ascending by accuracy (weakest first); a tap opens the chapter.
class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.topicAccuracy),
      body: QeAsyncView(
        value: ref.watch(_topicAccuracyProvider),
        onRetry: () => ref.invalidate(_topicAccuracyProvider),
        builder: (topics) {
          if (topics.isEmpty) {
            return Center(
              child: QeEmptyState(
                title: context.l10n.insufficientData,
                hint: context.l10n.needAtLeast5ReviewsPerTopic,
                icon: Icons.bar_chart,
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: topics.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final topic = topics[index];
              final pct = (topic.accuracy * 100).toStringAsFixed(0);
              final accuracyColor = topic.accuracy >= 0.8
                  ? context.qeColors.qeSuccess
                  : topic.accuracy >= 0.6
                  ? context.qeColors.qeWarning
                  : theme.colorScheme.error;

              return InkWell(
                borderRadius: QeBorderRadius.lg,
                onTap: () => context.push(
                  '/${QeRoutes.library}/${topic.packId}'
                  '/chapter/${topic.topicId}',
                ),
                child: QePanel(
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
                        padding: const EdgeInsets.all(6),
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$pct%',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: accuracyColor,
                              fontWeight: FontWeight.bold,
                            ),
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
                              textDirection: contentDirection(topic.topicName),
                              textAlign: contentAlign(context),
                              style: theme.textTheme.titleSmall,
                            ),
                            // Two packs can have a chapter of the same name.
                            Text(
                              topic.packTitle,
                              textDirection: contentDirection(topic.packTitle),
                              textAlign: contentAlign(context),
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              context.l10n.reviewsCount(topic.reviewCount),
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
