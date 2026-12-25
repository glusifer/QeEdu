import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

class FilterSheet extends StatefulWidget {
  final List<Topic> topics;
  final List<String> types;
  final QuestionFilter selected;

  const FilterSheet({
    super.key,
    required this.topics,
    required this.types,
    required this.selected,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late int? _topicId = widget.selected.topicId;
  late String? _type = widget.selected.qtype;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 16,
        bottom:
            MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom +
            16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.filterQuestions,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _topicId = null;
                      _type = null;
                    });
                  },
                  child: Text(context.l10n.clear),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.topic,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 8,
              children: widget.topics.map((t) {
                return ChoiceChip(
                  label: Text(t.name),
                  selected: _topicId == t.id,
                  onSelected: (selected) {
                    setState(() => _topicId = selected ? t.id : null);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.questionType,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 8,
              children: widget.types.map((t) {
                return ChoiceChip(
                  label: Text(_typeLabel(context.l10n, t)),
                  selected: _type == t,
                  onSelected: (selected) {
                    setState(() => _type = selected ? t : null);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop<QuestionFilter>(context, (
                    packId: widget.selected.packId,
                    topicId: _topicId,
                    qtype: _type,
                  ));
                },
                child: Text(context.l10n.applyFilters),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _typeLabel(AppLocalizations l10n, String type) =>
      switch (type) {
        QTypes.single => l10n.questionTypeSingle,
        QTypes.multi => l10n.questionTypeMulti,
        QTypes.truefalse => l10n.questionTypeTrueFalse,
        _ => type,
      };
}
