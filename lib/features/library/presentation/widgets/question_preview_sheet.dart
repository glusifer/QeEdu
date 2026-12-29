import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/core/utils/question_uid_formatter.dart';
import 'package:qe_edu/features/collections/data/collections_repository.dart';
import 'package:qe_edu/features/collections/presentation/collection_picker_sheet.dart';
import 'package:qe_edu/features/learning/domain/choice_filler.dart';
import 'package:qe_edu/features/library/data/question_edits_repository.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/presentation/own_media_sheet.dart';
import 'package:qe_edu/features/media/presentation/question_media.dart';
import 'package:qe_edu/features/notes/data/notes_repository.dart';
import 'package:qe_edu/features/notes/presentation/note_editor_sheet.dart';
import 'package:qe_edu/features/speech/domain/card_words.dart';
import 'package:qe_edu/features/speech/presentation/word_sounds.dart';

class QuestionPreviewSheet extends ConsumerWidget {
  final QuestionWithTopic questionWithTopic;

  const QuestionPreviewSheet({super.key, required this.questionWithTopic});

  static Future<void> show(BuildContext context, QuestionWithTopic question) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => QuestionPreviewSheet(questionWithTopic: question),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = questionWithTopic.question.id;
    ref.listen(questionProvider(id), (_, now) {
      // Deleted from the page that changes it, which is still open above.
      final route = ModalRoute.of(context);
      if (now is AsyncData && now.value == null && (route?.isActive ?? false)) {
        Navigator.of(context).removeRoute(route!);
      }
    });
    // As it is after a change; the one it was opened with until that is read.
    final q = (ref.watch(questionProvider(id)).valueOrNull ?? questionWithTopic)
        .question;
    final isEdited = ref.watch(packVersionProvider(id)).valueOrNull != null;
    final theme = Theme.of(context);
    final isOwn = isOwnUid(q.questionUid);
    final isStarred = ref.watch(isStarredProvider(q.id));
    final hasNote = ref.watch(hasNoteProvider(q.id));
    final inCollection = ref.watch(inOwnCollectionProvider(q.id));

    // Both are written by the importer: option texts, and the positions of
    // the correct ones.
    final options = (jsonDecode(q.optionsJson) as List).cast<String>();
    final correct = (jsonDecode(q.correctJson) as List).cast<int>();

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.l10n.questionPreviewTitle(
                    formatQuestionUid(context.l10n, q.questionUid),
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          // Below the title: beside it they leave no room for its text.
          Wrap(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: isOwn
                    ? context.l10n.editWord
                    : context.l10n.editQuestion,
                onPressed: () => unawaited(
                  context.push(
                    '/${QeRoutes.library}/${q.packId}/'
                    '${isOwn ? 'words' : 'questions'}/${q.id}',
                  ),
                ),
              ),
              OwnMediaButton(questionId: q.id),
              IconButton(
                icon: Icon(
                  hasNote ? Icons.note : Icons.note_add_outlined,
                  color: hasNote ? theme.colorScheme.primary : null,
                ),
                tooltip: context.l10n.questionNote,
                onPressed: () => unawaited(NoteEditorSheet.show(context, q.id)),
              ),
              IconButton(
                icon: Icon(
                  inCollection ? Icons.bookmark : Icons.bookmark_border,
                  color: inCollection ? theme.colorScheme.primary : null,
                ),
                tooltip: context.l10n.addToCollection,
                onPressed: () =>
                    unawaited(CollectionPickerSheet.show(context, q.id)),
              ),
              IconButton(
                icon: Icon(
                  isStarred ? Icons.star : Icons.star_border,
                  color: isStarred ? theme.colorScheme.primary : null,
                ),
                tooltip: isStarred
                    ? context.l10n.removeFromStarred
                    : context.l10n.addToStarred,
                onPressed: () =>
                    ref.read(collectionsRepositoryProvider).toggleStarred(q.id),
              ),
            ],
          ),
          const Divider(),
          if (isEdited)
            Text(
              context.l10n.editedByYou,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            q.stem,
            textDirection: contentDirection(q.stem),
            textAlign: contentAlign(context),
            style: theme.textTheme.bodyLarge,
          ),
          // The preview marks the right answer, so nothing is given away.
          WordSounds(
            packId: q.packId,
            words: [...questionWords(q), ...answerWords(q)],
            question: questionToRead(q),
          ),
          QuestionMedia(
            questionId: q.id,
            mediaJson: q.mediaJson,
            place: MediaPlace.question,
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < options.length; i++)
            _buildOption(
              context,
              String.fromCharCode(65 + i),
              options[i],
              correct.contains(i),
            ),
          if (isOwn && options.length < ChoiceFiller.choices)
            Text(
              context.l10n.otherChoicesHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              context.l10n.explanation,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              q.explanation,
              textDirection: contentDirection(q.explanation),
              textAlign: contentAlign(context),
            ),
          ],
          QuestionMedia(
            questionId: q.id,
            mediaJson: q.mediaJson,
            place: MediaPlace.explanation,
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    String letter,
    String text,
    bool isCorrect,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final success = context.qeColors.qeSuccess;
    final color = isCorrect
        ? success.withValues(alpha: 0.12)
        : Colors.transparent;
    final borderColor = isCorrect ? success : colorScheme.outlineVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor),
        borderRadius: QeBorderRadius.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$letter.',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isCorrect ? success : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              textDirection: contentDirection(text),
              textAlign: contentAlign(context),
              style: TextStyle(color: isCorrect ? success : null),
            ),
          ),
          if (isCorrect) Icon(Icons.check_circle, color: success, size: 20),
        ],
      ),
    );
  }
}
