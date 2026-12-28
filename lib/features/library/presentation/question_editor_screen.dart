import 'dart:async';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';
import 'package:qe_edu/features/library/data/question_edits_repository.dart';
import 'package:qe_edu/features/library/domain/question_text.dart';
import 'package:qe_edu/features/library/presentation/widgets/editor_form.dart';
import 'package:qe_edu/features/media/presentation/own_media_sheet.dart';

/// Changes a question that came with a pack: its text, its answers and which
/// of them are right.
class QuestionEditorScreen extends ConsumerStatefulWidget {
  const QuestionEditorScreen({super.key, required this.questionId});

  final int questionId;

  @override
  ConsumerState<QuestionEditorScreen> createState() =>
      _QuestionEditorScreenState();
}

class _QuestionEditorScreenState extends ConsumerState<QuestionEditorScreen> {
  /// As many as a pack can have (docs/pack_format.md §12.5).
  static const _maxOptions = 6;

  final _form = GlobalKey<FormState>();
  final _stem = TextEditingController();
  final _explanation = TextEditingController();
  final _reference = TextEditingController();
  List<TextEditingController> _options = [];

  /// Positions of the right answers in [_options].
  Set<int> _correct = {};

  /// The question when the page opened; null until it is read.
  QuestionText? _before;
  bool _isLoading = true;
  bool _isSaving = false;
  EditorOutcome? _outcome;

  List<TextEditingController> get _fields => [
    _stem,
    ..._options,
    _explanation,
    _reference,
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final id = widget.questionId;
    final found = (await ref.read(dbProvider).questionsDao.getWithTopics([
      id,
    ]))[id];
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (found == null) return;
      final text = _before = QuestionText.of(found.question);
      _stem.text = text.stem;
      _explanation.text = text.explanation;
      _reference.text = text.reference;
      _options = [for (final o in text.options) TextEditingController(text: o)];
      _correct = {...text.correct};
    });
  }

  /// What the page says now, without the answers left empty.
  QuestionText _read(QuestionText before) {
    final options = <String>[];
    final correct = <int>[];
    for (final (i, field) in _options.indexed) {
      final option = field.text.trim();
      if (option.isEmpty) continue;
      if (_correct.contains(i)) correct.add(options.length);
      options.add(option);
    }
    return QuestionText(
      type: before.type,
      stem: _stem.text.trim(),
      options: options,
      // A pack may list them in another order, which is no change.
      correct: setEquals(correct.toSet(), before.correct.toSet())
          ? before.correct
          : correct,
      explanation: _explanation.text.trim(),
      reference: _reference.text.trim(),
    );
  }

  /// Why the answers of [text] can't be saved. The rules are the importer's.
  String? _answerProblem(QuestionText text) {
    final l10n = context.l10n;
    if (text.options.length < 2) return l10n.twoAnswersNeeded;
    final distinct = {for (final o in text.options) o.toLowerCase()};
    if (distinct.length < text.options.length) return l10n.answersMustDiffer;
    if (text.type == QTypes.multi) {
      return text.correct.isEmpty || text.correct.length == text.options.length
          ? l10n.rightAndWrongNeeded
          : null;
    }
    return text.correct.length == 1 ? null : l10n.rightAnswerNeeded;
  }

  Future<void> _save(QuestionText before) async {
    final text = _read(before);
    final problem = _answerProblem(text);
    final isValid = _form.currentState!.validate();
    setState(
      () => _outcome = problem == null ? null : (text: problem, isError: true),
    );
    if (!isValid || problem != null) return;
    await _write((edits) => edits.save(widget.questionId, text));
  }

  Future<void> _restore() async {
    final l10n = context.l10n;
    if (!await QeConfirmDialog.show(
      context,
      title: l10n.restoreOriginalTitle,
      content: l10n.restoreOriginalHint,
      confirmLabel: l10n.restore,
      isDestructive: true,
    )) {
      return;
    }
    await _write((edits) => edits.restore(widget.questionId));
  }

  /// Runs [change] and closes the page, or says why it failed.
  Future<void> _write(
    Future<void> Function(QuestionEditsRepository) change,
  ) async {
    if (_isSaving || !mounted) return;
    setState(() => _isSaving = true);
    try {
      await change(ref.read(questionEditsRepositoryProvider));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _outcome = (text: context.l10n.errorWithDetails('$e'), isError: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final before = _before;
    final isEdited =
        ref.watch(packVersionProvider(widget.questionId)).valueOrNull != null;
    return UnsavedChangesGuard(
      fields: _fields,
      hasChanges: () => before != null && !_read(before).sameAs(before),
      child: Scaffold(
        appBar: QeAppBar(
          title: l10n.editQuestion,
          actions: [
            if (isEdited)
              IconButton(
                icon: const Icon(Icons.settings_backup_restore),
                tooltip: l10n.restoreOriginal,
                onPressed: _isSaving ? null : () => unawaited(_restore()),
              ),
            if (before != null) OwnMediaButton(questionId: widget.questionId),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : before == null
            ? Center(child: Text(l10n.noQuestionsFound))
            : _buildForm(context, before),
      ),
    );
  }

  Widget _buildForm(BuildContext context, QuestionText before) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isMulti = before.type == QTypes.multi;
    final isFixed = before.type == QTypes.truefalse;
    final hint = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(QeSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: QeSpace.lg,
                children: [
                  Text(l10n.editQuestionHint, style: hint),
                  EditorField(
                    controller: _stem,
                    label: '${l10n.question} *',
                    maxLength: 2000,
                    isMultiline: true,
                    validator: (text) =>
                        text!.trim().isEmpty ? l10n.fieldRequired : null,
                  ),
                  Text(
                    isMulti ? l10n.markRightAnswers : l10n.markRightAnswer,
                    style: hint,
                  ),
                  RadioGroup<int>(
                    groupValue: _correct.firstOrNull,
                    onChanged: (i) => setState(() => _correct = {i!}),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: QeSpace.md,
                      children: [
                        for (final (i, field) in _options.indexed)
                          Row(
                            children: [
                              Semantics(
                                label: l10n.correctAnswer,
                                child: isMulti
                                    ? Checkbox(
                                        value: _correct.contains(i),
                                        onChanged: (isRight) => setState(
                                          () => _correct = isRight!
                                              ? {..._correct, i}
                                              : ({..._correct}..remove(i)),
                                        ),
                                      )
                                    : Radio<int>(value: i),
                              ),
                              const SizedBox(width: QeSpace.xs),
                              Expanded(
                                child: isFixed
                                    ? Text(field.text)
                                    : EditorField(
                                        controller: field,
                                        label: l10n.answerLetter(
                                          String.fromCharCode(65 + i),
                                        ),
                                        maxLength: 500,
                                      ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (!isFixed && _options.length < _maxOptions)
                    OutlinedButton.icon(
                      onPressed: () => setState(
                        () => _options = [..._options, TextEditingController()],
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addAnswer),
                    ),
                  EditorField(
                    controller: _explanation,
                    label: l10n.explanation,
                    maxLength: 4000,
                    isMultiline: true,
                  ),
                  EditorField(
                    controller: _reference,
                    label: l10n.reference,
                    maxLength: 200,
                  ),
                ],
              ),
            ),
          ),
          EditorSaveBar(
            label: l10n.save,
            isSaving: _isSaving,
            onSave: () => unawaited(_save(before)),
            outcome: _outcome,
          ),
        ],
      ),
    );
  }
}
