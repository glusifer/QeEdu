import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

class ChapterDetailScreen extends ConsumerStatefulWidget {
  final int packId;
  final int topicId;

  const ChapterDetailScreen({
    super.key,
    required this.packId,
    required this.topicId,
  });

  @override
  ConsumerState<ChapterDetailScreen> createState() =>
      _ChapterDetailScreenState();
}

class _ChapterDetailScreenState extends ConsumerState<ChapterDetailScreen> {
  bool _isIntroExpanded = false;
  bool _hasMarkedSeen = false;

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(chapterDetailStatsProvider(widget.topicId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const QeAppBar(title: 'Chapter Detail'),
      body: statsAsync.when(
        data: (stats) {
          if (stats == null) {
            return const Center(child: Text('Chapter not found'));
          }

          if (!stats.topic.introSeen && !_hasMarkedSeen) {
            _hasMarkedSeen = true;
            _isIntroExpanded = true;
            Future.microtask(() {
              ref.read(libraryRepositoryProvider).markIntroSeen(widget.topicId);
            });
          }

          final bool hasIntroContent =
              stats.topic.summary.isNotEmpty ||
              stats.topic.keyPoints.isNotEmpty ||
              stats.topic.whyEssential.isNotEmpty;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                stats.topic.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (hasIntroContent)
                QeExpansionCard(
                  title: 'Chapter Intro',
                  initiallyExpanded: _isIntroExpanded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (stats.topic.summary.isNotEmpty) ...[
                        Text(
                          'Summary',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(stats.topic.summary),
                        const SizedBox(height: 16),
                      ],
                      if (stats.topic.keyPoints.isNotEmpty) ...[
                        Text(
                          'Key Points',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(stats.topic.keyPoints),
                        const SizedBox(height: 16),
                      ],
                      if (stats.topic.whyEssential.isNotEmpty) ...[
                        Text(
                          'Why Essential',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(stats.topic.whyEssential),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Statistics',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.5,
                children: [
                  QeMetricTile(
                    value: '${stats.totalQuestions}',
                    label: 'Total Questions',
                  ),
                  QeMetricTile(value: '${stats.due}', label: 'Due for Review'),
                  QeMetricTile(
                    value: '${stats.weak}',
                    label: 'Weak',
                    accent: context.qeColors.qeWarning,
                  ),
                  QeMetricTile(
                    value: '${stats.mastered}',
                    label: 'Mastered',
                    accent: context.qeColors.qeMastered,
                  ),
                  QeMetricTile(
                    value: stats.accuracy != null
                        ? '${stats.accuracy!.toStringAsFixed(1)}%'
                        : 'N/A',
                    label: 'Accuracy',
                    accent: context.qeColors.qeSuccess,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: QeBorderRadius.round,
                  ),
                  minimumSize: const Size(0, 48),
                ),
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => SessionSetupSheet(
                      mode: 'custom',
                      packId: widget.packId,
                      topicId: widget.topicId,
                      maxAvailable: stats.totalQuestions,
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Practice this chapter'),
              ),
              if (stats.weak > 0) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: QeBorderRadius.round,
                    ),
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => SessionSetupSheet(
                        mode: 'weak',
                        packId: widget.packId,
                        topicId: widget.topicId,
                        maxAvailable: stats.weak,
                      ),
                    );
                  },
                  icon: const Icon(Icons.trending_down),
                  label: const Text('Practice weak in this chapter'),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
