import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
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
        title: context.l10n.library,
        actions: [
          if (_segment == _LibrarySegment.collections)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: context.l10n.newCollection,
              onPressed: () =>
                  CollectionsScreen.createCollectionDialog(context, ref),
            ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: context.l10n.searchLibrary,
            onPressed: () => context.pushNamed(QeRoutes.search),
          ),
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: context.l10n.certifications,
            onPressed: () {
              context.push('/${QeRoutes.library}/certifications');
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: context.l10n.generatePackWithAi,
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
              segments: [
                ButtonSegment(
                  value: _LibrarySegment.packs,
                  label: Text(context.l10n.packs),
                  icon: const Icon(Icons.library_books),
                ),
                ButtonSegment(
                  value: _LibrarySegment.collections,
                  label: Text(context.l10n.collections),
                  icon: const Icon(Icons.bookmark),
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
              tooltip: context.l10n.importContent,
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
                  decoration: InputDecoration(
                    labelText: context.l10n.searchPacks,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val.trim();
                    });
                  },
                ),
              ),
            if (packs.isEmpty)
              Expanded(
                child: Center(
                  child: QeEmptyState(
                    title: context.l10n.noPacksInstalled,
                    hint: context.l10n.noPacksInstalledHint,
                    icon: Icons.library_books,
                  ),
                ),
              )
            else if (filteredPacks.isEmpty)
              Expanded(
                child: Center(child: Text(context.l10n.noPacksMatchYourSearch)),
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
          context.l10n.errorWithDetails(error.toString()),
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
      items.add(group.certification?.name ?? context.l10n.uncategorized);
      items.addAll(matched);
    }

    if (items.isEmpty) {
      return Center(child: Text(context.l10n.noPacksMatchYourSearch));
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
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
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
        title: Text(context.l10n.renamePack),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: context.l10n.packTitle,
            border: const OutlineInputBorder(),
          ),
          maxLength: 120,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty) {
                Navigator.pop(ctx, newTitle);
              }
            },
            child: Text(context.l10n.save),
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
