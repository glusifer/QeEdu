import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/domain/option_order.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';
import 'package:qe_edu/features/notes/data/notes_repository.dart';
import 'package:qe_edu/features/notes/presentation/note_editor_sheet.dart';

import 'qe_option_tile.dart';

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

  const QuestionCard({
    super.key,
    required this.question,
    required this.sessionId,
    required this.position,
    required this.isRevealed,
    this.isSaving = false,
    required this.onReveal,
    required this.onNext,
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

  @override
  void initState() {
    super.initState();
    _parseJson();
  }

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMulti = widget.question.qtype == 'multi';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(
          widget.question.stem,
          textDirection: contentDirection(widget.question.stem),
          style: theme.textTheme.headlineSmall,
        ),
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
        if (isMulti && !widget.isRevealed)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: FilledButton(
              onPressed: _selectedIndices.isEmpty ? null : _reveal,
              child: Text(context.l10n.confirm),
            ),
          ),
        if (widget.isRevealed) ...[
          const SizedBox(height: 16),
          QePanel(
            color: (_wasCorrect == false)
                ? theme.colorScheme.errorContainer
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (_wasCorrect == false) ...[
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      context.l10n.explanation,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: (_wasCorrect == false)
                            ? theme.colorScheme.error
                            : null,
                      ),
                    ),
                    const Spacer(),
                    Consumer(
                      builder: (context, ref, child) {
                        final noteAsync = ref.watch(
                          questionNoteProvider(widget.question.id),
                        );
                        final hasNote =
                            noteAsync.valueOrNull?.isNotEmpty ?? false;

                        return IconButton(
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
          const SizedBox(height: 24),
          FilledButton(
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
          ),
        ],
      ],
    );
  }
}
