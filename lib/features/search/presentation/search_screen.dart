import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';
import 'package:qe_edu/features/search/data/search_repository.dart';
import 'package:qe_edu/features/search/presentation/widgets/highlight_text_builder.dart';

final searchProvider = FutureProvider.autoDispose
    .family<List<SearchResult>, String>((ref, query) async {
      if (query.isEmpty) return [];
      final repo = ref.watch(searchRepositoryProvider);
      return repo.search(query);
    });

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(achievementEngineProvider).evaluateUiInteraction('search');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _query = query;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(searchProvider(_query));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: context.l10n.searchQuestionsHint,
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: context.l10n.clear,
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
            ),
        ],
      ),
      body: _query.isEmpty
          ? Center(
              child: QeEmptyState(
                title: context.l10n.searchLibrary,
                hint: context.l10n.searchLibraryHint,
                icon: Icons.search,
              ),
            )
          : searchResults.when(
              data: (results) {
                if (results.isEmpty) {
                  return Center(
                    child: QeEmptyState(
                      title: context.l10n.noResults,
                      hint: context.l10n.noResultsHint,
                      icon: Icons.search_off,
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final result = results[index];
                    return ListTile(
                      title: Text.rich(
                        HighlightTextBuilder.build(result.snippetStem, context),
                        textDirection: HighlightTextBuilder.direction(
                          result.snippetStem,
                        ),
                        textAlign: contentAlign(context),
                      ),
                      subtitle: result.snippetExplanation.isEmpty
                          ? null
                          : Text.rich(
                              HighlightTextBuilder.build(
                                result.snippetExplanation,
                                context,
                                baseStyle: Theme.of(
                                  context,
                                ).textTheme.bodySmall,
                              ),
                              textDirection: HighlightTextBuilder.direction(
                                result.snippetExplanation,
                              ),
                              textAlign: contentAlign(context),
                            ),
                      onTap: () async {
                        await QuestionPreviewSheet.show(
                          context,
                          result.questionWithTopic,
                        );
                        // It may have been changed there.
                        if (mounted) ref.invalidate(searchProvider(_query));
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(
                child: Text(
                  context.l10n.errorWithDetails(e.toString()),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
    );
  }
}
