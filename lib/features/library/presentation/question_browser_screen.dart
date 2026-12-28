import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/widgets/filter_sheet.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_preview_sheet.dart';
import 'package:qe_edu/features/library/presentation/widgets/question_row.dart';

class QuestionBrowserScreen extends ConsumerStatefulWidget {
  final int packId;

  const QuestionBrowserScreen({super.key, required this.packId});

  @override
  ConsumerState<QuestionBrowserScreen> createState() =>
      _QuestionBrowserScreenState();
}

class _QuestionBrowserScreenState extends ConsumerState<QuestionBrowserScreen> {
  late QuestionFilter _filter = (
    packId: widget.packId,
    topicId: null,
    qtype: null,
  );

  bool get _isFiltered => _filter.topicId != null || _filter.qtype != null;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(achievementEngineProvider).evaluateUiInteraction('browser');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(questionCountProvider(_filter));

    return Scaffold(
      appBar: QeAppBar(
        title: context.l10n.questions,
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: _isFiltered ? Theme.of(context).colorScheme.primary : null,
            ),
            tooltip: context.l10n.filterQuestions,
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      body: count.when(
        data: (count) => count == 0
            ? Center(
                child: Text(
                  _isFiltered
                      ? context.l10n.noQuestionsMatchTheFilters
                      : context.l10n.noQuestionsFound,
                ),
              )
            : Scrollbar(
                child: ListView.builder(
                  // A new filter starts at the top.
                  key: ValueKey(_filter),
                  itemCount: count,
                  // Every row gets two lines for the question. With one known
                  // height, a jump to the end skips the rows in between.
                  prototypeItem: const ListTile(
                    title: Text('\n'),
                    subtitle: Text(''),
                  ),
                  itemBuilder: (context, index) =>
                      _QuestionAt(filter: _filter, index: index),
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) =>
            Center(child: Text(context.l10n.errorWithDetails(e.toString()))),
      ),
    );
  }

  Future<void> _openFilterSheet() async {
    final chapters = await ref
        .read(libraryRepositoryProvider)
        .watchChapterStats(widget.packId)
        .first;
    final types = await ref
        .read(dbProvider)
        .questionsDao
        .getTypes(widget.packId);
    if (!mounted) return;
    final result = await showModalBottomSheet<QuestionFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      builder: (context) => FilterSheet(
        topics: [for (final c in chapters) c.topic],
        types: types,
        selected: _filter,
      ),
    );
    if (result != null && mounted) setState(() => _filter = result);
  }
}

/// The question at [index] of the list, from the page that holds it.
class _QuestionAt extends ConsumerWidget {
  final QuestionFilter filter;
  final int index;

  const _QuestionAt({required this.filter, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final question = ref
        .watch(
          questionPageProvider((
            filter: filter,
            page: index ~/ questionPageSize,
          )),
        )
        .valueOrNull
        ?.elementAtOrNull(index % questionPageSize);
    if (question == null) return const SizedBox.shrink(); // still loading
    return QuestionRow(
      questionWithTopic: question,
      onTap: () => QuestionPreviewSheet.show(context, question),
    );
  }
}
