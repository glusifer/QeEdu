import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/certifications/data/certifications_repository.dart';
import 'package:qe_edu/features/collections/presentation/collections_screen.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';

enum _LibrarySegment { packs, collections }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _LibrarySegment _segment = _LibrarySegment.packs;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final packsAsyncValue = ref.watch(packsStreamProvider);

    return Scaffold(
      appBar: QeAppBar(
        title: 'Library',
        actions: [
          if (_segment == _LibrarySegment.collections)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'New Collection',
              onPressed: () =>
                  CollectionsScreen.createCollectionDialog(context, ref),
            ),
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: 'Certifications',
            onPressed: () {
              context.push('/${QeRoutes.library}/certifications');
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Generate Pack with AI',
            onPressed: () {
              context.push('/${QeRoutes.library}/generate');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: QeSegmented<_LibrarySegment>(
              selected: {_segment},
              onSelectionChanged: (s) => setState(() => _segment = s.first),
              segments: const [
                ButtonSegment(
                  value: _LibrarySegment.packs,
                  label: Text('Packs'),
                  icon: Icon(Icons.library_books),
                ),
                ButtonSegment(
                  value: _LibrarySegment.collections,
                  label: Text('Collections'),
                  icon: Icon(Icons.bookmark),
                ),
              ],
            ),
          ),
          Expanded(
            child: _segment == _LibrarySegment.collections
                ? const CollectionsScreen()
                : _packsBody(packsAsyncValue),
          ),
        ],
      ),
      floatingActionButton: _segment == _LibrarySegment.packs
          ? FloatingActionButton(
              onPressed: () => context.push('/${QeRoutes.import}'),
              child: const Icon(Icons.file_upload),
            )
          : null,
    );
  }

  Widget _packsBody(AsyncValue<List<Pack>> packsAsyncValue) {
    final groupsAsync = ref.watch(packGroupsProvider);

    return packsAsyncValue.when(
        data: (packs) {
          final filteredPacks = _searchQuery.isEmpty
              ? packs
              : packs
                    .where(
                      (p) => p.title.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ),
                    )
                    .toList();

          return Column(
            children: [
              if (packs.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search Packs',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.trim();
                      });
                    },
                  ),
                ),
              if (packs.isEmpty)
                const Expanded(
                  child: Center(
                    child: QeEmptyState(
                      title: 'No Packs Installed',
                      hint: 'Tap the + button to import a CSV pack.',
                      icon: Icons.library_books,
                    ),
                  ),
                )
              else if (filteredPacks.isEmpty)
                const Expanded(
                  child: Center(child: Text('No packs match your search.')),
                )
              else
                Expanded(
                  child: groupsAsync.maybeWhen(
                    data: (groups) {
                      final hasCertGroups = groups.any(
                        (g) => g.certification != null,
                      );
                      return hasCertGroups
                          ? _groupedPackList(groups)
                          : _flatPackList(filteredPacks);
                    },
                    orElse: () => _flatPackList(filteredPacks),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
  }

  Widget _flatPackList(List<Pack> packs) {
    return ListView.builder(
      itemCount: packs.length,
      itemBuilder: (context, index) {
        final pack = packs[index];
        return PackCard(
          pack: pack,
          onTap: () => context.push('/${QeRoutes.library}/${pack.id}'),
          onRename: () => _showRenameDialog(context, pack.id, pack.title),
        );
      },
    );
  }

  /// Renders packs sectioned by certification (nearest exam first), with an
  /// "Uncategorized" section last for packs with no linked certification.
  Widget _groupedPackList(List<PackGroup> groups) {
    final items = <Object>[];
    for (final group in groups) {
      final matched = _searchQuery.isEmpty
          ? group.packs
          : group.packs
                .where(
                  (p) => p.title.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ),
                )
                .toList();
      if (matched.isEmpty) continue;
      items.add(group.certification?.name ?? 'Uncategorized');
      items.addAll(matched);
    }

    if (items.isEmpty) {
      return const Center(child: Text('No packs match your search.'));
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              item,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }
        final pack = item as Pack;
        return PackCard(
          pack: pack,
          onTap: () => context.push('/${QeRoutes.library}/${pack.id}'),
          onRename: () => _showRenameDialog(context, pack.id, pack.title),
        );
      },
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    int packId,
    String currentTitle,
  ) async {
    final controller = TextEditingController(text: currentTitle);

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Pack'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Pack Title',
            border: OutlineInputBorder(),
          ),
          maxLength: 120,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty) {
                Navigator.pop(ctx, newTitle);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && context.mounted) {
      await ref.read(libraryRepositoryProvider).renamePack(packId, result);
    }
    controller.dispose();
  }
}
