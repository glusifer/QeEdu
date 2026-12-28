import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class FilterSheet extends StatefulWidget {
  final List<String> availableTopics;
  final List<String> availableTypes;
  final String? selectedTopic;
  final String? selectedType;

  const FilterSheet({
    super.key,
    required this.availableTopics,
    required this.availableTypes,
    this.selectedTopic,
    this.selectedType,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String? _topic;
  String? _type;

  @override
  void initState() {
    super.initState();
    _topic = widget.selectedTopic;
    _type = widget.selectedType;
  }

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.filterQuestions,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _topic = null;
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
              children: widget.availableTopics.map((t) {
                return ChoiceChip(
                  label: Text(t),
                  selected: _topic == t,
                  onSelected: (selected) {
                    setState(() => _topic = selected ? t : null);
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
              children: widget.availableTypes.map((t) {
                return ChoiceChip(
                  label: Text(t),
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
                  Navigator.pop(context, {'topic': _topic, 'type': _type});
                },
                child: Text(context.l10n.applyFilters),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
