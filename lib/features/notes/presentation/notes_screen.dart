import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/question_uid_formatter.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/notes/data/notes_repository.dart';
import 'package:qe_edu/features/notes/presentation/note_editor_sheet.dart';

class NotesScreen extends ConsumerWidget {
  final int packId;

  const NotesScreen({super.key, required this.packId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(allNotesProvider(packId));

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.myNotes),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return Center(
              child: QeEmptyState(
                icon: Icons.notes_rounded,
                title: context.l10n.noNotesYet,
                hint: context.l10n.noNotesYetHint,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            itemBuilder: (context, index) => _NoteCard(item: notes[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text(context.l10n.errorWithDetails('$e'))),
      ),
    );
  }
}

class _NoteCard extends StatefulWidget {
  final NoteWithQuestion item;

  const _NoteCard({required this.item});

  @override
  State<_NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<_NoteCard> {
  bool _showExplanation = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = widget.item.question;
    final t = widget.item.topic;
    final note = widget.item.note;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: const RoundedRectangleBorder(borderRadius: QeBorderRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: UID + topic + edit button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formatQuestionUid(context.l10n, q.questionUid),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Chip(
                        label: Text(t.name),
                        labelStyle: theme.textTheme.labelSmall,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        shape: const StadiumBorder(),
                        side: BorderSide.none,
                        backgroundColor: theme.colorScheme.secondaryContainer,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.editNote,
                  icon: const Icon(Icons.edit_note_rounded),
                  color: theme.colorScheme.primary,
                  onPressed: () => NoteEditorSheet.show(context, q.id),
                ),
              ],
            ),

            // Stem
            Text(
              q.stem,
              textDirection: contentDirection(q.stem),
              textAlign: contentAlign(context),
              style: theme.textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Note body
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(
                        alpha: 0.4,
                      ),
                      borderRadius: QeBorderRadius.lg,
                    ),
                    child: Text(
                      note.body,
                      textDirection: contentDirection(note.body),
                      textAlign: contentAlign(context),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
            ),

            // Explanation (expandable)
            if (q.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              InkWell(
                borderRadius: QeBorderRadius.lg,
                onTap: () =>
                    setState(() => _showExplanation = !_showExplanation),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        _showExplanation
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _showExplanation
                            ? context.l10n.hideExplanation
                            : context.l10n.showExplanation,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showExplanation) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: QeBorderRadius.lg,
                  ),
                  child: Text(
                    q.explanation,
                    textDirection: contentDirection(q.explanation),
                    textAlign: contentAlign(context),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
