import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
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

const questionPageSize = 50;

final questionCountProvider = StreamProvider.autoDispose
    .family<int, QuestionFilter>(
      (ref, filter) => ref.watch(dbProvider).questionsDao.watchCount(filter),
    );

/// One page of the question browser; only the pages on screen are kept.
final questionPageProvider = StreamProvider.autoDispose
    .family<List<QuestionWithTopic>, ({QuestionFilter filter, int page})>(
      (ref, key) => ref
          .watch(dbProvider)
          .questionsDao
          .watchPage(
            key.filter,
            limit: questionPageSize,
            offset: key.page * questionPageSize,
          ),
    );

final chapterStatsProvider = StreamProvider.autoDispose
    .family<List<ChapterStats>, int>((ref, packId) {
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.watchChapterStats(packId);
    });

final chapterDetailStatsProvider = StreamProvider.autoDispose
    .family<ChapterDetailStats?, int>((ref, topicId) {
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

  Future<void> setPaused(int packId, bool paused) =>
      _db.packsDao.setPaused(packId, paused);

  Future<void> renamePack(int packId, String newTitle) async {
    await _db.packsDao.renamePack(
      packId,
      newTitle,
      nowMs: _clock.now().millisecondsSinceEpoch,
    );
  }

  /// The pack's chapters in order. A chapter whose questions were all removed
  /// by a pack update only exists to keep their progress, so it is left out.
  Stream<List<ChapterStats>> watchChapterStats(int packId) {
    final counts = _ChapterCounts(_db);
    final query = counts.query([counts.total, counts.weak, counts.mastered])
      ..where(_db.topics.packId.equals(packId))
      ..groupBy([_db.topics.id], having: counts.total.isBiggerThanValue(0))
      ..orderBy([
        OrderingTerm.asc(_db.topics.sortOrder),
        OrderingTerm.asc(_db.topics.id),
      ]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          ChapterStats(
            topic: row.readTable(_db.topics),
            totalQuestions: row.read(counts.total)!,
            weakQuestions: row.read(counts.weak)!,
            masteredQuestions: row.read(counts.mastered)!,
          ),
      ],
    );
  }

  Stream<ChapterDetailStats?> watchChapterDetailStats(int topicId) =>
      _chapterDetail(topicId).watchSingleOrNull();

  Future<ChapterDetailStats?> getChapterDetailStats(int topicId) =>
      _chapterDetail(topicId).getSingleOrNull();

  Selectable<ChapterDetailStats> _chapterDetail(int topicId) {
    final counts = _ChapterCounts(_db);
    final due = counts.dueBy(logicalDayEnd(_clock.now()));

    // The share of correct answers, in its own query: joined to the counts,
    // every answer would count its question once more (audit C-02).
    final answered = _db.alias(_db.questions, 'answered');
    final correct = _db.reviewLog.wasCorrect.cast<int>().avg();
    final accuracy = subqueryExpression<double>(
      _db.selectOnly(_db.reviewLog).join([
          innerJoin(
            answered,
            answered.id.equalsExp(_db.reviewLog.questionId),
            useColumns: false,
          ),
        ])
        ..addColumns([correct])
        ..where(
          answered.topicId.equalsExp(_db.topics.id) &
              answered.isActive.equals(true),
        ),
    );

    final query =
        counts.query([
            counts.total,
            due,
            counts.weak,
            counts.mastered,
            accuracy,
          ])
          ..where(_db.topics.id.equals(topicId))
          ..groupBy([_db.topics.id]);
    return query.map((row) {
      final share = row.read(accuracy);
      return ChapterDetailStats(
        topic: row.readTable(_db.topics),
        totalQuestions: row.read(counts.total)!,
        due: row.read(due)!,
        weak: row.read(counts.weak)!,
        mastered: row.read(counts.mastered)!,
        accuracy: share == null ? null : share * 100,
      );
    });
  }

  Future<void> markIntroSeen(int topicId) async {
    await (_db.update(_db.topics)..where((t) => t.id.equals(topicId))).write(
      const TopicsCompanion(introSeen: Value(true)),
    );
  }
}

/// Counts of a chapter's active questions, by review state. SQLite does the
/// counting: a pack with 50,000 questions would otherwise be read whole.
class _ChapterCounts {
  _ChapterCounts(this._db);

  final QeDatabase _db;

  late final total = _db.questions.id.count();
  late final weak = _count(_db.reviewStates.isWeak.equals(true));
  late final mastered = _count(masteredWhere(_db.reviewStates));

  Expression<int> dueBy(DateTime end) => _count(
    _db.reviewStates.srsState.equals('fresh').not() &
        _db.reviewStates.dueAt.isSmallerOrEqualValue(
          end.millisecondsSinceEpoch,
        ),
  );

  Expression<int> _count(Expression<bool> filter) => _db.questions.id.count(
    filter: _db.reviewStates.isSuspended.equals(false) & filter,
  );

  JoinedSelectStatement<HasResultSet, dynamic> query(
    List<Expression<Object>> columns,
  ) => _db.select(_db.topics).join([
    leftOuterJoin(
      _db.questions,
      _db.questions.topicId.equalsExp(_db.topics.id) &
          _db.questions.isActive.equals(true),
      useColumns: false,
    ),
    leftOuterJoin(
      _db.reviewStates,
      _db.reviewStates.questionId.equalsExp(_db.questions.id),
      useColumns: false,
    ),
  ])..addColumns(columns);
}
