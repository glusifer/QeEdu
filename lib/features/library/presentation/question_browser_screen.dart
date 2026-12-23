import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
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
  String? _selectedTopic;
  String? _selectedType;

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
    final questionsAsync = ref.watch(questionsStreamProvider(widget.packId));

    return Scaffold(
      appBar: QeAppBar(
        title: context.l10n.questions,
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: (_selectedTopic != null || _selectedType != null)
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            onPressed: () => _openFilterSheet(questionsAsync.valueOrNull ?? []),
          ),
        ],
      ),
      body: questionsAsync.when(
        data: (allQuestions) {
          if (allQuestions.isEmpty) {
            return Center(child: Text(context.l10n.noQuestionsFound));
          }

          final questions = allQuestions.where((q) {
            if (_selectedTopic != null && q.topic.name != _selectedTopic) {
              return false;
            }
            if (_selectedType != null && q.question.qtype != _selectedType) {
              return false;
            }
            return true;
          }).toList();

          if (questions.isEmpty) {
            return Center(child: Text(context.l10n.noQuestionsMatchTheFilters));
          }

          return ListView.builder(
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final qt = questions[index];
              return QuestionRow(
                questionWithTopic: qt,
                onTap: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) =>
                        QuestionPreviewSheet(questionWithTopic: qt),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) =>
            Center(child: Text(context.l10n.errorWithDetails(e.toString()))),
      ),
    );
  }

  void _openFilterSheet(List<QuestionWithTopic> allQuestions) async {
    if (allQuestions.isEmpty) return;

    final topics =
        allQuestions.map((q) => q.topic.name.toString()).toSet().toList()
          ..sort();
    final types =
        allQuestions.map((q) => q.question.qtype.toString()).toSet().toList()
          ..sort();

    final result = await showModalBottomSheet<Map<String, String?>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      builder: (context) => FilterSheet(
        availableTopics: topics,
        availableTypes: types,
        selectedTopic: _selectedTopic,
        selectedType: _selectedType,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedTopic = result['topic'];
        _selectedType = result['type'];
      });
    }
  }
}
