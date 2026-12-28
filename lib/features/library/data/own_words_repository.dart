import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/import/domain/content_hash.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/learning/domain/choice_filler.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';

final ownWordsRepositoryProvider = Provider<OwnWordsRepository>(
  (ref) => OwnWordsRepository(
    ref.watch(dbProvider),
    ref.watch(clockProvider),
    ref.watch(ownMediaRepositoryProvider),
    ref.watch(mediaStoreProvider),
  ),
);

/// What the learner fills in for a word of their own.
class OwnWord {
  const OwnWord({
    required this.topicId,
    required this.word,
    required this.answer,
    this.wrongAnswers = const [],
    this.explanation = '',
    this.reference = '',
  });

  /// Reads back a question [OwnWordsRepository] wrote.
  factory OwnWord.of(Question question) {
    final options = (jsonDecode(question.optionsJson) as List).cast<String>();
    return OwnWord(
      topicId: question.topicId,
      word: question.stem,
      answer: options.first,
      wrongAnswers: options.sublist(1),
      explanation: question.explanation,
      reference: question.reference,
    );
  }

  final int topicId;
  final String word;
  final String answer;

  /// As many as the learner typed; a session borrows the rest (see
  /// [ChoiceFiller]).
  final List<String> wrongAnswers;
  final String explanation;
  final String reference;
}

/// Words the learner added to a pack by hand. They are ordinary questions with
/// an id no pack can have, so pack updates leave them alone.
class OwnWordsRepository {
  const OwnWordsRepository(this._db, this._clock, this._ownMedia, this._store);

  final QeDatabase _db;
  final Clock _clock;
  final OwnMediaRepository _ownMedia;
  final MediaStore _store;

  Future<Question?> find(int questionId) => (_db.select(
    _db.questions,
  )..where((q) => q.id.equals(questionId))).getSingleOrNull();

  /// Whether a session could ask [word] with at least one wrong choice.
  Future<bool> hasWrongChoice(int packId, OwnWord word, {int? exceptId}) async {
    if (word.wrongAnswers.isNotEmpty) return true;
    final borrowed = await ChoiceFiller(_db).borrow(
      packId: packId,
      topicId: word.topicId,
      word: word.word,
      options: [word.answer],
      count: 1,
      random: Random(0),
      exceptId: exceptId,
    );
    return borrowed.isNotEmpty;
  }

  /// Adds [word] with its pictures and videos, or nothing at all when one of
  /// the files can't be used: then it throws a MediaException.
  Future<int> add(int packId, OwnWord word, {List<File> media = const []}) =>
      _db.transaction(() async {
        final now = _clock.now();
        final uid = '$ownUidPrefix${now.microsecondsSinceEpoch}';
        final id = await _db
            .into(_db.questions)
            .insert(
              _content(word, uid).copyWith(
                packId: Value(packId),
                questionUid: Value(uid),
                updatedAt: Value(now.millisecondsSinceEpoch),
              ),
            );
        await _db.learningDao.ensureReviewStatesExist();
        await _changeQuestionCount(packId, 1);
        for (final file in media) {
          await _ownMedia.add(id, file);
        }
        return id;
      });

  /// Changes a word. It stays the same question, so it keeps its schedule.
  Future<void> update(Question question, OwnWord word) =>
      (_db.update(_db.questions)..where((q) => q.id.equals(question.id))).write(
        _content(
          word,
          question.questionUid,
        ).copyWith(updatedAt: Value(_clock.now().millisecondsSinceEpoch)),
      );

  /// Deletes a word with its schedule, note and pictures.
  Future<void> delete(Question question) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.questions,
      )..where((q) => q.id.equals(question.id))).go();
      await _changeQuestionCount(question.packId, -1);
    });
    await _store.collectGarbage(_db);
  }

  Future<void> _changeQuestionCount(int packId, int by) => _db.customUpdate(
    'UPDATE packs SET question_count = question_count + ? WHERE id = ?',
    variables: [Variable.withInt(by), Variable.withInt(packId)],
    updates: {_db.packs},
    updateKind: UpdateKind.update,
  );

  QuestionsCompanion _content(OwnWord word, String uid) {
    // The right answer first; a session shuffles them.
    final options = [word.answer, ...word.wrongAnswers];
    return QuestionsCompanion(
      topicId: Value(word.topicId),
      contentHash: Value(
        ContentHash.generate(
          ParsedQuestion(
            id: uid,
            type: QTypes.single,
            question: word.word,
            options: options,
            correctIndices: const [0],
            explanation: word.explanation,
            topic: '',
            difficulty: 3,
            tags: const [],
          ),
        ),
      ),
      qtype: const Value(QTypes.single),
      stem: Value(word.word),
      optionsJson: Value(jsonEncode(options)),
      correctJson: const Value('[0]'),
      explanation: Value(word.explanation),
      reference: Value(word.reference),
    );
  }
}
