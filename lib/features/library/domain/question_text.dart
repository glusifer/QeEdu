import 'dart:convert';

import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/domain/content_hash.dart';

/// The parts of a question the learner can change. For a question of a pack,
/// the pack's own version of them is kept beside it (question_revisions), so
/// that it can be restored and a pack update can tell who changed what.
class QuestionText {
  const QuestionText({
    required this.type,
    required this.stem,
    required this.options,
    required this.correct,
    this.explanation = '',
    this.reference = '',
  });

  QuestionText.of(Question question)
    : type = question.qtype,
      stem = question.stem,
      options = (jsonDecode(question.optionsJson) as List).cast<String>(),
      correct = (jsonDecode(question.correctJson) as List).cast<int>(),
      explanation = question.explanation,
      reference = question.reference;

  factory QuestionText.decode(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return QuestionText(
      type: map['type'] as String,
      stem: map['stem'] as String,
      options: (map['options'] as List).cast<String>(),
      correct: (map['correct'] as List).cast<int>(),
      explanation: map['explanation'] as String,
      reference: map['reference'] as String,
    );
  }

  final String type;
  final String stem;
  final List<String> options;

  /// Positions in [options].
  final List<int> correct;
  final String explanation;
  final String reference;

  String encode() => jsonEncode({
    'type': type,
    'stem': stem,
    'options': options,
    'correct': correct,
    'explanation': explanation,
    'reference': reference,
  });

  bool sameAs(QuestionText other) => encode() == other.encode();

  String get _answers => jsonEncode([type, options, correct]);

  /// [question] with this text.
  Question applyTo(Question question) => question.copyWith(
    qtype: type,
    stem: stem,
    optionsJson: jsonEncode(options),
    correctJson: jsonEncode(correct),
    explanation: explanation,
    reference: reference,
    contentHash: ContentHash.compute(
      type: type,
      stem: stem,
      options: options,
      correct: correct,
      explanation: explanation,
    ),
  );

  /// This text, changed by the learner from [before], after the pack moved on
  /// to [now]: what they changed stays, the rest follows the pack. The answers
  /// count as one part, because mixing two versions of them could mark a wrong
  /// one as right.
  QuestionText rebase({
    required QuestionText before,
    required QuestionText now,
  }) {
    final answers = _answers == before._answers ? now : this;
    return QuestionText(
      type: answers.type,
      options: answers.options,
      correct: answers.correct,
      stem: stem == before.stem ? now.stem : stem,
      explanation: explanation == before.explanation
          ? now.explanation
          : explanation,
      reference: reference == before.reference ? now.reference : reference,
    );
  }
}
