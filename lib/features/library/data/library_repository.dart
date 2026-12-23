import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/learning/domain/mastery.dart';
import 'package:qe_edu/features/library/domain/chapter_detail_stats.dart';
import 'package:qe_edu/features/library/domain/chapter_stats.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  final db = ref.watch(dbProvider);
  return LibraryRepository(db, ref.watch(clockProvider));
});

final packsStreamProvider = StreamProvider<List<Pack>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchAllPacks();
});

final questionsStreamProvider =
    StreamProvider.family<List<QuestionWithTopic>, int>((ref, packId) {
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.watchQuestions(packId);
    });

final chapterStatsProvider = StreamProvider.family<List<ChapterStats>, int>((
  ref,
  packId,
) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchChapterStats(packId);
});

final chapterDetailStatsProvider =
    StreamProvider.family<ChapterDetailStats?, int>((ref, topicId) {
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.watchChapterDetailStats(topicId);
    });

class LibraryRepository {
  final QeDatabase _db;
  final Clock _clock;

  LibraryRepository(this._db, this._clock);

  Stream<List<Pack>> watchAllPacks() {
    return _db.packsDao.watchAllPacks();
  }

  Future<void> deletePack(int id) async {
    await _db.packsDao.deletePack(id);
  }

  Stream<List<QuestionWithTopic>> watchQuestions(int packId) {
    return _db.questionsDao.watchQuestionsWithTopics(packId);
  }

  Future<void> renamePack(int packId, String newTitle) async {
    await _db.packsDao.renamePack(
      packId,
      newTitle,
      nowMs: _clock.now().millisecondsSinceEpoch,
    );
  }

  Stream<List<ChapterStats>> watchChapterStats(int packId) {
    final query =
        _db.select(_db.topics).join([
            leftOuterJoin(
              _db.questions,
              _db.questions.topicId.equalsExp(_db.topics.id),
            ),
            leftOuterJoin(
              _db.reviewStates,
              _db.reviewStates.questionId.equalsExp(_db.questions.id),
            ),
            leftOuterJoin(
              _db.reviewLog,
              _db.reviewLog.questionId.equalsExp(_db.questions.id),
            ),
          ])
          ..where(_db.topics.packId.equals(packId))
          ..orderBy([OrderingTerm.asc(_db.topics.sortOrder)]);

    return query.watch().map((rows) {
      final map = <int, ChapterStats>{};
      for (final row in rows) {
        final topic = row.readTable(_db.topics);
        final question = row.readTableOrNull(_db.questions);
        final review = row.readTableOrNull(_db.reviewStates);

        if (!map.containsKey(topic.id)) {
          map[topic.id] = ChapterStats(
            topic: topic,
            totalQuestions: 0,
            weakQuestions: 0,
            masteredQuestions: 0,
          );
        }

        if (question != null && question.isActive) {
          final current = map[topic.id]!;
          final int newTotal = current.totalQuestions + 1;
          int newWeak = current.weakQuestions;
          int newMastered = current.masteredQuestions;

          if (review != null) {
            if (review.isWeak) newWeak++;
            if (isReviewStateMastered(review)) {
              newMastered++;
            }
          }

          map[topic.id] = ChapterStats(
            topic: topic,
            totalQuestions: newTotal,
            weakQuestions: newWeak,
            masteredQuestions: newMastered,
          );
        }
      }
      // A chapter whose questions were all removed by a pack update only
      // exists to keep their progress.
      return map.values.where((c) => c.totalQuestions > 0).toList()
        ..sort((a, b) => a.topic.sortOrder.compareTo(b.topic.sortOrder));
    });
  }

  Stream<ChapterDetailStats?> watchChapterDetailStats(int topicId) {
    final query = _db.select(_db.topics).join([
      leftOuterJoin(
        _db.questions,
        _db.questions.topicId.equalsExp(_db.topics.id),
      ),
      leftOuterJoin(
        _db.reviewStates,
        _db.reviewStates.questionId.equalsExp(_db.questions.id),
      ),
      leftOuterJoin(
        _db.reviewLog,
        _db.reviewLog.questionId.equalsExp(_db.questions.id),
      ),
    ])..where(_db.topics.id.equals(topicId));

    return query.watch().asyncMap((_) async {
      return await getChapterDetailStats(topicId);
    });
  }

  Future<ChapterDetailStats?> getChapterDetailStats(int topicId) async {
    final topic = await (_db.select(
      _db.topics,
    )..where((t) => t.id.equals(topicId))).getSingleOrNull();
    if (topic == null) return null;

    final now = _clock.now();
    final endOfTodayMs =
        DateTime(
          now.year,
          now.month,
          now.day,
        ).add(const Duration(days: 1)).millisecondsSinceEpoch -
        1;

    final qRows = await (_db.select(
      _db.questions,
    )..where((q) => q.topicId.equals(topicId) & q.isActive.equals(true))).get();
    final questionIds = qRows.map((q) => q.id).toList();

    int due = 0;
    int weak = 0;
    int mastered = 0;

    if (questionIds.isNotEmpty) {
      final reviews = await (_db.select(
        _db.reviewStates,
      )..where((r) => r.questionId.isIn(questionIds))).get();
      for (final r in reviews) {
        if (!r.isSuspended) {
          if (r.isWeak) weak++;
          if (r.srsState == 'review' || r.srsState == 'learning') {
            if (r.dueAt != null && r.dueAt! <= endOfTodayMs) due++;
          }
          if (isReviewStateMastered(r)) mastered++;
        }
      }
    }

    double? accuracy;
    if (questionIds.isNotEmpty) {
      final logRows = await (_db.select(
        _db.reviewLog,
      )..where((l) => l.questionId.isIn(questionIds))).get();
      if (logRows.isNotEmpty) {
        final correct = logRows.where((l) => l.wasCorrect).length;
        accuracy = (correct / logRows.length) * 100;
      }
    }

    return ChapterDetailStats(
      topic: topic,
      totalQuestions: qRows.length,
      due: due,
      weak: weak,
      mastered: mastered,
      accuracy: accuracy,
    );
  }

  Future<void> markIntroSeen(int topicId) async {
    await (_db.update(_db.topics)..where((t) => t.id.equals(topicId))).write(
      const TopicsCompanion(introSeen: Value(true)),
    );
  }
}
