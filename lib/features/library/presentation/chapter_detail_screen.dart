import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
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
      appBar: QeAppBar(
        title: context.l10n.chapterDetail,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: context.l10n.addWord,
            onPressed: () => context.push(
              '/${QeRoutes.library}/${widget.packId}/words/new'
              '?chapter=${widget.topicId}',
            ),
          ),
        ],
      ),
      body: statsAsync.when(
        data: (stats) {
          if (stats == null) {
            return Center(child: Text(context.l10n.chapterNotFound));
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
                  title: context.l10n.chapterIntro,
                  initiallyExpanded: _isIntroExpanded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (stats.topic.summary.isNotEmpty) ...[
                        Text(
                          context.l10n.summary,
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
                          context.l10n.keyPoints,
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
                          context.l10n.whyEssential,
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
                context.l10n.statistics,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              QeMetricGrid(
                tiles: [
                  QeMetricTile(
                    value: '${stats.totalQuestions}',
                    label: context.l10n.totalQuestions,
                  ),
                  QeMetricTile(
                    value: '${stats.due}',
                    label: context.l10n.dueForReview,
                  ),
                  QeMetricTile(
                    value: '${stats.weak}',
                    label: context.l10n.weak,
                    accent: context.qeColors.qeWarning,
                  ),
                  QeMetricTile(
                    value: '${stats.mastered}',
                    label: context.l10n.mastered,
                    accent: context.qeColors.qeMastered,
                  ),
                  QeMetricTile(
                    value: stats.accuracy != null
                        ? '${stats.accuracy!.toStringAsFixed(1)}%'
                        : context.l10n.notAvailable,
                    label: context.l10n.accuracy,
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
                label: Text(context.l10n.practiceThisChapter),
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
                  label: Text(context.l10n.practiceWeakInThisChapter),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) =>
            Center(child: Text(context.l10n.errorWithDetails(e.toString()))),
      ),
    );
  }
}
