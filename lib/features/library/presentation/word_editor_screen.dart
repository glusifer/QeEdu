import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/services/file_picker_service.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/data/own_words_repository.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/presentation/media_problem_text.dart';
import 'package:qe_edu/features/media/presentation/own_media_sheet.dart';

/// Adds words to a pack by hand, one after the other, or changes one that was
/// added this way.
class WordEditorScreen extends ConsumerStatefulWidget {
  const WordEditorScreen({
    super.key,
    required this.packId,
    this.topicId,
    this.questionId,
  });

  final int packId;

  /// The chapter to start with; null lets the learner choose.
  final int? topicId;

  /// The word to change; null adds new ones.
  final int? questionId;

  @override
  ConsumerState<WordEditorScreen> createState() => _WordEditorScreenState();
}

class _WordEditorScreenState extends ConsumerState<WordEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _word = TextEditingController();
  final _answer = TextEditingController();
  final _wrongAnswers = List.generate(3, (_) => TextEditingController());
  final _explanation = TextEditingController();
  final _reference = TextEditingController();
  final _wordFocus = FocusNode();

  late int? _topicId = widget.topicId;
  List<File> _media = const [];

  /// The word being changed, once it is read.
  Question? _question;
  late bool _isLoading = widget.questionId != null;
  bool _isSaving = false;

  /// Nothing can be borrowed from the pack, so the learner has to give at
  /// least one wrong answer.
  bool _needsWrongAnswer = false;

  /// How the last save went, shown above the button: a snack bar would cover
  /// it, and the next word is waiting.
  ({String text, bool isError})? _outcome;

  /// What the fields held when they were last saved or cleared.
  late String _untouched = _contents;

  late final _picker = ref.read(filePickerProvider);

  bool get _isNew => widget.questionId == null;

  List<TextEditingController> get _fields => [
    _word,
    _answer,
    ..._wrongAnswers,
    _explanation,
    _reference,
  ];

  String get _contents => [
    for (final field in _fields) field.text.trim(),
    for (final file in _media) file.path,
    if (!_isNew) '$_topicId',
  ].join('\n');

  @override
  void initState() {
    super.initState();
    _untouched = _contents;
    if (!_isNew) unawaited(_load());
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    _wordFocus.dispose();
    if (_media.isNotEmpty) unawaited(_picker.forgetPicked());
    super.dispose();
  }

  Future<void> _load() async {
    final found = await ref
        .read(ownWordsRepositoryProvider)
        .find(widget.questionId!);
    final question = found != null && isOwnUid(found.questionUid)
        ? found
        : null;
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _question = question;
      if (question == null) return;
      final word = OwnWord.of(question);
      _topicId = word.topicId;
      _word.text = word.word;
      _answer.text = word.answer;
      for (final (i, wrong) in word.wrongAnswers.indexed) {
        _wrongAnswers[i].text = wrong;
      }
      _explanation.text = word.explanation;
      _reference.text = word.reference;
      _untouched = _contents;
    });
  }

  OwnWord _read() => OwnWord(
    topicId: _topicId!,
    word: _word.text.trim(),
    answer: _answer.text.trim(),
    wrongAnswers: {
      for (final field in _wrongAnswers)
        if (field.text.trim() case final text when text.isNotEmpty) text,
    }.toList(),
    explanation: _explanation.text.trim(),
    reference: _reference.text.trim(),
  );

  Future<void> _save(List<Topic> chapters) async {
    if (_isSaving) return;
    _needsWrongAnswer = false;
    setState(() => _outcome = null);
    if (!_form.currentState!.validate()) return;
    final words = ref.read(ownWordsRepositoryProvider);
    final l10n = context.l10n;
    final word = _read();
    setState(() => _isSaving = true);
    String? error;
    try {
      if (!await words.hasWrongChoice(
        widget.packId,
        word,
        exceptId: widget.questionId,
      )) {
        if (!mounted) return;
        _needsWrongAnswer = true;
        _form.currentState!.validate();
        return;
      }
      if (_question case final question?) {
        await words.update(question, word);
      } else {
        await words.add(widget.packId, word, media: _media);
      }
    } on MediaException catch (e) {
      error = mediaProblemText(l10n, e.problem);
    } catch (e) {
      error = l10n.errorWithDetails('$e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
    if (!mounted) return;
    if (error != null) {
      return setState(() => _outcome = (text: error!, isError: true));
    }

    if (!_isNew) {
      _untouched = _contents;
      return Navigator.pop(context);
    }
    final chapter = chapters.firstWhere((t) => t.id == word.topicId).name;
    _outcome = (text: l10n.wordAdded(word.word, chapter), isError: false);
    _startNext();
  }

  /// Empties the page for the next word of the same chapter.
  void _startNext() {
    if (_media.isNotEmpty) unawaited(_picker.forgetPicked());
    setState(() {
      for (final field in _fields) {
        field.clear();
      }
      _media = const [];
      _untouched = _contents;
    });
    _wordFocus.requestFocus();
  }

  Future<void> _delete(Question question) async {
    final l10n = context.l10n;
    final words = ref.read(ownWordsRepositoryProvider);
    if (!await QeConfirmDialog.show(
      context,
      title: l10n.deleteNamed(question.stem),
      content: l10n.deleteWordHint,
      confirmLabel: l10n.delete,
      isDestructive: true,
    )) {
      return;
    }
    await words.delete(question);
    if (!mounted) return;
    _untouched = _contents;
    Navigator.pop(context);
  }

  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final leave = await QeConfirmDialog.show(
      context,
      title: l10n.discardWordTitle,
      content: l10n.discardWordHint,
      confirmLabel: l10n.discard,
      isDestructive: true,
    );
    if (!leave || !mounted) return;
    _untouched = _contents;
    Navigator.pop(context);
  }

  Future<void> _addMedia() async {
    final file = await _picker.pickMedia();
    if (file != null && mounted) setState(() => _media = [..._media, file]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final question = _question;
    final chapters = ref.watch(chapterStatsProvider(widget.packId));
    return ListenableBuilder(
      listenable: Listenable.merge(_fields),
      builder: (_, child) => PopScope(
        canPop: _contents == _untouched,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_confirmLeave());
        },
        child: child!,
      ),
      child: Scaffold(
        appBar: QeAppBar(
          title: _isNew ? l10n.addWord : l10n.editWord,
          actions: [
            if (question != null) ...[
              OwnMediaButton(questionId: question.id),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.delete,
                onPressed: () => unawaited(_delete(question)),
              ),
            ],
          ],
        ),
        body: chapters.when(
          data: (stats) => _isLoading
              ? const Center(child: CircularProgressIndicator())
              : stats.isEmpty || (!_isNew && question == null)
              ? Center(child: Text(l10n.noChaptersFound))
              : _buildForm(context, [for (final s in stats) s.topic]),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l10n.errorWithDetails('$e'))),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<Topic> chapters) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (chapters.length == 1) _topicId ??= chapters.single.id;
    if (!chapters.any((t) => t.id == _topicId)) _topicId = null;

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
                  DropdownButtonFormField<int>(
                    key: ValueKey(_topicId),
                    initialValue: _topicId,
                    isExpanded: true,
                    itemHeight: null,
                    decoration: _decoration('${l10n.chapter} *'),
                    hint: Text(l10n.chooseChapter),
                    items: [
                      for (final chapter in chapters)
                        DropdownMenuItem(
                          value: chapter.id,
                          child: Text(chapter.name),
                        ),
                    ],
                    selectedItemBuilder: (_) => [
                      for (final chapter in chapters)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            chapter.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    validator: (id) => id == null ? l10n.chooseChapter : null,
                    onChanged: (id) => setState(() => _topicId = id),
                  ),
                  _field(
                    _word,
                    '${l10n.word} *',
                    maxLength: 2000,
                    focusNode: _wordFocus,
                    validator: _required,
                  ),
                  _field(
                    _answer,
                    '${l10n.answer} *',
                    maxLength: 500,
                    validator: _required,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.optionalFields,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: QeSpace.xs),
                      Text(
                        l10n.wrongAnswersHint,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  for (final (i, field) in _wrongAnswers.indexed)
                    _field(
                      field,
                      l10n.wrongAnswerNumber(i + 1),
                      maxLength: 500,
                      validator: (text) => _wrongAnswerProblem(i, text),
                    ),
                  _field(
                    _explanation,
                    l10n.explanation,
                    maxLength: 4000,
                    isMultiline: true,
                  ),
                  _field(_reference, l10n.reference, maxLength: 200),
                  if (_isNew) ...[
                    for (final file in _media)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.photo_library_outlined),
                        title: Text(p.basename(file.path)),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: l10n.delete,
                          onPressed: () => setState(
                            () => _media = [..._media]..remove(file),
                          ),
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => unawaited(_addMedia()),
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(l10n.addPictureOrVideo),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_outcome case final outcome?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: QeSpace.lg),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  outcome.text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: outcome.isError
                        ? theme.colorScheme.error
                        : context.qeColors.qeSuccess,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: QeSpace.lg,
              vertical: QeSpace.sm,
            ),
            child: QePrimaryButton(
              label: _isSaving
                  ? l10n.saving
                  : _isNew
                  ? l10n.addWord
                  : l10n.save,
              onPressed: _isSaving ? null : () => unawaited(_save(chapters)),
            ),
          ),
        ],
      ),
    );
  }

  String? _required(String? text) =>
      text!.trim().isEmpty ? context.l10n.fieldRequired : null;

  String? _wrongAnswerProblem(int index, String? text) {
    final wrong = text!.trim().toLowerCase();
    if (wrong.isNotEmpty && wrong == _answer.text.trim().toLowerCase()) {
      return context.l10n.wrongAnswerIsRight;
    }
    if (index == 0 &&
        _needsWrongAnswer &&
        _wrongAnswers.every((field) => field.text.trim().isEmpty)) {
      return context.l10n.wrongAnswerNeeded;
    }
    return null;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required int maxLength,
    FocusNode? focusNode,
    bool isMultiline = false,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    focusNode: focusNode,
    minLines: isMultiline ? 2 : 1,
    maxLines: isMultiline ? 6 : 1,
    textInputAction: isMultiline
        ? TextInputAction.newline
        : TextInputAction.next,
    inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    decoration: _decoration(label),
    validator: validator,
  );

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    errorMaxLines: 3,
    border: const OutlineInputBorder(borderRadius: QeBorderRadius.lg),
  );
}
