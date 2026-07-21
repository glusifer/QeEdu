import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/library/domain/chapter_stats.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  final db = ref.watch(dbProvider);
  return LibraryRepository(db);
});

final packsStreamProvider = StreamProvider<List<Pack>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchAllPacks();
});

final questionsStreamProvider = StreamProvider.family<List<QuestionWithTopic>, int>((ref, packId) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchQuestions(packId);
});

final chapterStatsProvider = StreamProvider.family<List<ChapterStats>, int>((ref, packId) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchChapterStats(packId);
});

class LibraryRepository {
  final QeDatabase _db;

  LibraryRepository(this._db);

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
    await _db.packsDao.renamePack(packId, newTitle);
  }

  Stream<List<ChapterStats>> watchChapterStats(int packId) {
    final query = _db.select(_db.topics).join([
      leftOuterJoin(
        _db.questions,
        _db.questions.topicId.equalsExp(_db.topics.id),
      ),
      leftOuterJoin(
        _db.reviewStates,
        _db.reviewStates.questionId.equalsExp(_db.questions.id),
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
            if (review.intervalDays >= 30 && review.consecutiveCorrect >= 4) {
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
      return map.values.toList()..sort((a, b) => a.topic.sortOrder.compareTo(b.topic.sortOrder));
    });
  }
}
