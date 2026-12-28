import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/learning/domain/option_order.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';

typedef _Candidate = ({String stem, String answer, bool isAlike});

/// Gives words added by hand their missing wrong choices: right answers of
/// other questions in the pack. They are chosen for each session and never
/// stored, so they get better as the learner adds words.
class ChoiceFiller {
  const ChoiceFiller(this._db);

  final QeDatabase _db;

  /// How many choices a word added by hand is asked with.
  static const choices = 4;

  /// [queue] with the missing choices filled in. The same [seed] gives the
  /// same choices as long as the pack doesn't change.
  Future<List<Question>> fill(List<Question> queue, {required int seed}) async {
    if (!queue.any((q) => isOwnUid(q.questionUid))) return queue;
    return [
      for (final q in queue)
        if (isOwnUid(q.questionUid)) await _filled(q, seed) else q,
    ];
  }

  Future<Question> _filled(Question q, int seed) async {
    final options = (jsonDecode(q.optionsJson) as List).cast<String>();
    final missing = choices - options.length;
    if (missing <= 0) return q;
    final borrowed = await borrow(
      packId: q.packId,
      topicId: q.topicId,
      word: q.stem,
      options: options,
      count: missing,
      random: Random(seed ^ q.id),
      exceptId: q.id,
    );
    return q.copyWith(optionsJson: jsonEncode([...options, ...borrowed]));
  }

  /// Up to [count] wrong choices for [word], whose first option is the right
  /// one. Answers of about as many words come first, because a long sentence
  /// between single words gives the answer away; then the word's own chapter.
  Future<List<String>> borrow({
    required int packId,
    required int topicId,
    required String word,
    required List<String> options,
    required int count,
    required Random random,
    int? exceptId,
  }) async {
    final picked = <String>[];
    final taken = {for (final o in options) _normal(o)};

    void take(Iterable<_Candidate> group) {
      for (final c in group.toList()..shuffle(random)) {
        if (picked.length == count) return;
        if (taken.add(_normal(c.answer))) picked.add(c.answer);
      }
    }

    Future<List<_Candidate>> candidates({required bool inChapter}) async {
      final all = await _candidates(
        packId,
        topicId,
        options.first,
        exceptId,
        inChapter: inChapter,
      );
      // Another right answer to the same word isn't wrong.
      for (final c in all) {
        if (_normal(c.stem) == _normal(word)) taken.add(_normal(c.answer));
      }
      return [
        for (final c in all)
          if (!dependsOnOrder(c.answer)) c,
      ];
    }

    final chapter = await candidates(inChapter: true);
    take(chapter.where((c) => c.isAlike));
    if (picked.length == count) return picked;

    final others = await candidates(inChapter: false);
    take(others.where((c) => c.isAlike));
    take(chapter);
    take(others);
    return picked;
  }

  /// Right answers in the chapter, or in the rest of the pack, the ones most
  /// like [answer] first. SQLite chooses them: a pack can hold 50,000.
  Future<List<_Candidate>> _candidates(
    int packId,
    int topicId,
    String answer,
    int? exceptId, {
    required bool inChapter,
  }) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT stem, answer, ABS(
            LENGTH(answer) - LENGTH(REPLACE(answer, ' ', '')) - ?1
          ) * 3 <= 3 + ?1 AS is_alike
          FROM (
            SELECT id, stem, json_extract(
              options_json, '\$[' || json_extract(correct_json, '\$[0]') || ']'
            ) AS answer
            FROM questions
            WHERE pack_id = ?2 AND topic_id ${inChapter ? '=' : '<>'} ?3
              AND is_active = 1 AND qtype = '${QTypes.single}' AND id <> ?4
          )
          WHERE answer <> ''
          ORDER BY is_alike DESC, ABS(LENGTH(answer) - ?5), id
          LIMIT 60
          ''',
          variables: [
            Variable.withInt(' '.allMatches(answer).length),
            Variable.withInt(packId),
            Variable.withInt(topicId),
            Variable.withInt(exceptId ?? -1),
            Variable.withInt(answer.length),
          ],
        )
        .get();
    return [
      for (final row in rows)
        (
          stem: row.read<String>('stem'),
          answer: row.read<String>('answer'),
          isAlike: row.read<bool>('is_alike'),
        ),
    ];
  }

  static String _normal(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
}
