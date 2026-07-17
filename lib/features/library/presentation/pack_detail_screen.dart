import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/learning/presentation/widgets/session_setup_sheet.dart';

class PackDetailScreen extends ConsumerWidget {
  final int packId;

  const PackDetailScreen({super.key, required this.packId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packsAsync = ref.watch(packsStreamProvider);
    final theme = Theme.of(context);

    return packsAsync.when(
      data: (packs) {
        final pack = packs.where((p) => p.id == packId).firstOrNull;

        if (pack == null) {
          return const Scaffold();
        }

        return Scaffold(
          appBar: QeAppBar(
            title: pack.title,
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref, pack.id, pack.title),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Metadata', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              _buildMetaItem(context, 'Author', pack.author),
              _buildMetaItem(context, 'Language', pack.language),
              _buildMetaItem(context, 'Version', pack.version.toString()),
              _buildMetaItem(context, 'Certification', pack.certification),
              _buildMetaItem(context, 'Description', pack.description),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/${QeRoutes.library}/${pack.id}/questions');
                },
                icon: const Icon(Icons.list),
                label: Text('Browse ${pack.questionCount} Questions'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => SessionSetupSheet(mode: 'custom', packId: pack.id),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('Custom Practice'),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        appBar: QeAppBar(title: 'Loading...'),
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => Scaffold(
        appBar: const QeAppBar(title: 'Error'),
        body: Center(child: Text(e.toString())),
      ),
    );
  }

  Widget _buildMetaItem(BuildContext context, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, int id, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Pack?'),
        content: Text('Are you sure you want to delete "$title"? This will remove all associated questions and progress.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await ref.read(libraryRepositoryProvider).deletePack(id);
      if (context.mounted) {
        context.pop(); // Go back to library
      }
    }
  }
}
