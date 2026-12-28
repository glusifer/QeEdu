import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/domain/option_order.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/presentation/own_media_sheet.dart';
import 'package:qe_edu/features/media/presentation/question_media.dart';
import 'package:qe_edu/features/notes/data/notes_repository.dart';
import 'package:qe_edu/features/notes/presentation/note_editor_sheet.dart';
import 'package:qe_edu/features/speech/domain/card_words.dart';
import 'package:qe_edu/features/speech/presentation/word_sounds.dart';

import 'qe_option_tile.dart';

/// A question with its options and, once answered, the explanation. The button
/// to go on stays below them on the screen, however long they are.
class QuestionCard extends ConsumerStatefulWidget {
  final Question question;

  /// Session id and queue position seed the option order (spec §13.4.4).
  final int sessionId;
  final int position;
  final bool isRevealed;

  /// The answer is being saved; "Next" is disabled until it's done.
  final bool isSaving;
  final void Function(bool isCorrect, List<int> selectedIndices) onReveal;
  final VoidCallback onNext;

  /// A video plays or a picture fills the screen, or that ended.
  final ValueChanged<bool>? onWatching;

  /// A word or the question is being said, or that ended.
  final ValueChanged<bool>? onListening;

  const QuestionCard({
    super.key,
    required this.question,
    required this.sessionId,
    required this.position,
    required this.isRevealed,
    this.isSaving = false,
    required this.onReveal,
    required this.onNext,
    this.onWatching,
    this.onListening,
  });

  @override
  ConsumerState<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends ConsumerState<QuestionCard> {
  final Set<int> _selectedIndices = {};
  late List<String> _options;
  late List<int> _correctIndices;
  late List<int> _shuffledIndices;
  bool? _wasCorrect;
  final _explanation = GlobalKey();

  @override
  void initState() {
    super.initState();
    _parseJson();
    if (widget.isRevealed) _showExplanation();
  }

  /// Scrolls just far enough to show that there is an explanation: with the
  /// button always in reach, it could be missed below the edge.
  void _showExplanation() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = _explanation.currentContext;
    if (!mounted || context == null) return;
    final reduceMotion =
        context.getInheritedWidgetOfExactType<QeMotion>()?.reduceMotion ??
        false;
    unawaited(
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
      ),
    );
  });

  @override
  void didUpdateWidget(covariant QuestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Position, not id: the same question can be re-asked back to back.
    if (oldWidget.position != widget.position ||
        oldWidget.question.id != widget.question.id) {
      _selectedIndices.clear();
      _wasCorrect = null;
      _parseJson();
    }
    if (widget.isRevealed && !oldWidget.isRevealed) _showExplanation();
  }

  void _parseJson() {
    try {
      final opts = jsonDecode(widget.question.optionsJson) as List<dynamic>;
      _options = opts.cast<String>();

      final cor = jsonDecode(widget.question.correctJson) as List<dynamic>;
      if (cor.isNotEmpty && cor.first is int) {
        _correctIndices = cor.cast<int>();
      } else {
        _correctIndices = [];
      }

      _shuffledIndices = optionOrder(
        options: _options,
        qtype: widget.question.qtype,
        questionUid: widget.question.questionUid,
        sessionId: widget.sessionId,
        position: widget.position,
      );
    } catch (e) {
      _options = ['Error parsing options'];
      _correctIndices = [];
      _shuffledIndices = [0];
    }
  }

  void _handleOptionTap(int index) {
    if (widget.question.qtype == QTypes.single ||
        widget.question.qtype == QTypes.truefalse) {
      setState(() {
        _selectedIndices.clear();
        _selectedIndices.add(index);
      });
      // Auto-reveal for single answers
      _reveal();
    } else {
      setState(() {
        if (_selectedIndices.contains(index)) {
          _selectedIndices.remove(index);
        } else {
          _selectedIndices.add(index);
        }
      });
    }
  }

  void _reveal() {
    if (_selectedIndices.isEmpty) return;

    bool isCorrect = false;
    if (widget.question.qtype == 'multi') {
      isCorrect =
          _selectedIndices.length == _correctIndices.length &&
          _selectedIndices.containsAll(_correctIndices);
    } else {
      isCorrect =
          _correctIndices.isNotEmpty &&
          _correctIndices.contains(_selectedIndices.first);
    }

    setState(() {
      _wasCorrect = isCorrect;
    });

    widget.onReveal(isCorrect, _selectedIndices.toList());
  }

  Widget _media(MediaPlace place) => QuestionMedia(
    questionId: widget.question.id,
    mediaJson: widget.question.mediaJson,
    place: place,
    onWatching: widget.onWatching,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMulti = widget.question.qtype == 'multi';

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(
          widget.question.stem,
          textDirection: contentDirection(widget.question.stem),
          style: theme.textTheme.headlineSmall,
        ),
        WordSounds(
          packId: widget.question.packId,
          words: questionWords(widget.question),
          question: questionToRead(widget.question),
          isAnswered: widget.isRevealed,
          onListening: widget.onListening,
        ),
        _media(MediaPlace.question),
        const SizedBox(height: 24),
        ...List.generate(_options.length, (uiIndex) {
          final realIndex = _shuffledIndices[uiIndex];
          final letter = String.fromCharCode(
            65 + uiIndex,
          ); // 'A', 'B', 'C', etc.
          return QeOptionTile(
            text: _options[realIndex],
            label: letter,
            isSelected: _selectedIndices.contains(realIndex),
            isRevealed: widget.isRevealed,
            isCorrect: _correctIndices.contains(realIndex),
            onTap: () => _handleOptionTap(realIndex),
          );
        }),
        if (widget.isRevealed) ...[
          const SizedBox(height: 4),
          QePanel(
            color: (_wasCorrect == false)
                ? theme.colorScheme.errorContainer
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  key: _explanation,
                  children: [
                    if (_wasCorrect == false) ...[
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        context.l10n.explanation,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: (_wasCorrect == false)
                              ? theme.colorScheme.error
                              : null,
                        ),
                      ),
                    ),
                    OwnMediaButton(questionId: widget.question.id),
                    Consumer(
                      builder: (context, ref, child) {
                        final hasNote = ref.watch(
                          hasNoteProvider(widget.question.id),
                        );

                        return IconButton(
                          tooltip: context.l10n.questionNote,
                          icon: Icon(
                            hasNote ? Icons.note : Icons.note_add_outlined,
                            color: hasNote ? theme.colorScheme.primary : null,
                          ),
                          onPressed: () {
                            NoteEditorSheet.show(context, widget.question.id);
                          },
                        );
                      },
                    ),
                  ],
                ),
                WordSounds(
                  packId: widget.question.packId,
                  words: answerWords(widget.question),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.question.explanation.isNotEmpty
                      ? widget.question.explanation
                      : context.l10n.noExplanationProvided,
                  textDirection: widget.question.explanation.isNotEmpty
                      ? contentDirection(widget.question.explanation)
                      : null,
                  style: TextStyle(
                    color: (_wasCorrect == false)
                        ? theme.colorScheme.onErrorContainer
                        : null,
                  ),
                ),
                _media(MediaPlace.explanation),
                if (widget.question.reference.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.referenceLabel(widget.question.reference),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: (_wasCorrect == false)
                          ? theme.colorScheme.onErrorContainer
                          : theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );

    final button = widget.isRevealed
        ? FilledButton(
            onPressed: widget.isSaving ? null : widget.onNext,
            child: widget.isSaving
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Text(context.l10n.saving),
                    ],
                  )
                : Text(context.l10n.next),
          )
        : isMulti
        ? FilledButton(
            onPressed: _selectedIndices.isEmpty ? null : _reveal,
            child: Text(context.l10n.confirm),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: content,
            ),
          ),
        ),
        if (button != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: button,
          ),
      ],
    );
  }
}
