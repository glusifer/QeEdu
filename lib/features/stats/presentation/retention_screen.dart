import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
import 'package:qe_edu/features/stats/presentation/providers/stats_dashboard_provider.dart';

final _retentionProvider = FutureProvider.autoDispose<RetentionData>(
  (ref) => ref.watch(statsRepositoryProvider).getRetention(30),
);

/// S-41: Retention detail screen showing mature vs young retention.
class RetentionScreen extends ConsumerWidget {
  const RetentionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.retention),
      body: QeAsyncView(
        value: ref.watch(_retentionProvider),
        onRetry: () => ref.invalidate(_retentionProvider),
        builder: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RetentionCard(
                  title: context.l10n.matureRetentionInterval,
                  rate: data.matureRate,
                  count: data.matureCount,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                _RetentionCard(
                  title: context.l10n.youngRetentionInterval,
                  rate: data.youngRate,
                  count: data.youngCount,
                  color: theme.colorScheme.onSurfaceVariant,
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

class _RetentionCard extends StatelessWidget {
  final String title;
  final double? rate;
  final int count;
  final Color color;

  const _RetentionCard({
    required this.title,
    required this.rate,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return QePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          const SizedBox(height: 8),
          if (rate case final rate?)
            Text(
              '${(rate * 100).toStringAsFixed(1)}%',
              style: text.displaySmall?.copyWith(
                fontFamily: QeFonts.mono,
                color: color,
              ),
            )
          else
            Text(
              context.l10n.insufficientData,
              style: text.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          Text(context.l10n.reviewsCount(count), style: text.bodySmall),
        ],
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
