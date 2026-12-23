import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

/// S-41: Retention detail screen showing mature vs young retention.
class RetentionScreen extends ConsumerWidget {
  const RetentionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(statsRepositoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.retention),
      body: FutureBuilder<RetentionData>(
        future: repo.getRetention(30),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Mature retention card
                QePanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.matureRetentionInterval,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.matureRate != null
                            ? '${(data.matureRate! * 100).toStringAsFixed(1)}%'
                            : context.l10n.insufficientData,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontFamily: QeFonts.mono,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        context.l10n.reviewsCount(data.matureCount),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Young retention card
                QePanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.youngRetentionInterval,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.youngRate != null
                            ? '${(data.youngRate! * 100).toStringAsFixed(1)}%'
                            : context.l10n.insufficientData,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontFamily: QeFonts.mono,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        context.l10n.reviewsCount(data.youngCount),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Comparison bar
                if (data.matureRate != null && data.youngRate != null)
                  QePanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.comparison,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 12),
                        _RetentionBar(
                          label: context.l10n.mature,
                          value: data.matureRate!,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        _RetentionBar(
                          label: context.l10n.young,
                          value: data.youngRate!,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RetentionBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _RetentionBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            color: color,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
