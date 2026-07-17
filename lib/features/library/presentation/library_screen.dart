import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packsAsyncValue = ref.watch(packsStreamProvider);

    return Scaffold(
      appBar: const QeAppBar(title: 'Library'),
      body: packsAsyncValue.when(
        data: (packs) {
          if (packs.isEmpty) {
            return const Center(
              child: QeEmptyState(
                title: 'No Packs Installed',
                hint: 'Tap the + button to import a CSV pack.',
                icon: Icons.library_books,
              ),
            );
          }
          return ListView.builder(
            itemCount: packs.length,
            itemBuilder: (context, index) {
              final pack = packs[index];
              return PackCard(
                pack: pack,
                onTap: () {
                  context.push('/${QeRoutes.library}/${pack.id}');
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/${QeRoutes.import}'),
        child: const Icon(Icons.file_upload),
      ),
    );
  }
}
