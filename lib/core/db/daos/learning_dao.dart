import 'package:drift/drift.dart';
import '../../utils/own_question.dart';
import '../../utils/take_turns.dart';
import '../qe_database.dart';
import '../tables.dart';

part 'learning_dao.g.dart';

@DriftAccessor(
  tables: [
    Questions,
    ReviewStates,
    Topics,
    Packs,
    Sessions,
    ReviewLog,
    DailyStats,
  ],
)
class LearningDao extends DatabaseAccessor<QeDatabase> with _$LearningDaoMixin {
  LearningDao(super.db);

  Expression<bool> get _isOwn => questions.questionUid.like('$ownUidPrefix%');

  /// Questions of packs the learner hasn't paused. Everything that serves or
  /// counts daily study asks for it; practice of one pack or chapter doesn't.
  Expression<bool> get inStudy => questions.packId.isNotInQuery(
    selectOnly(packs)
      ..addColumns([packs.id])
      ..where(packs.isPaused),
  );

  // We need custom queries here for building the queue.

  Future<List<Question>> getDueLearningCards(int nowMs, int limit) async {
    final query =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
            ),
          ])
          ..where(questions.isActive.equals(true))
          ..where(inStudy)
          ..where(reviewStates.srsState.isIn(['learning', 'relearning']))
          ..where(reviewStates.dueAt.isSmallerOrEqualValue(nowMs))
          ..where(reviewStates.isSuspended.equals(false))
          ..orderBy([OrderingTerm.asc(reviewStates.dueAt)])
          ..limit(limit);

    final results = await query.get();
    return results.map((row) => row.readTable(questions)).toList();
  }

  Future<List<Question>> getDueReviewCards(int endOfTodayMs, int limit) async {
    final query =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
            ),
          ])
          ..where(questions.isActive.equals(true))
          ..where(inStudy)
          ..where(reviewStates.srsState.equals('review'))
          ..where(reviewStates.dueAt.isSmallerOrEqualValue(endOfTodayMs))
          ..where(reviewStates.isSuspended.equals(false))
          // The most overdue first, then the weak ones (spec §13.10.1). Reviews
          // fall due at 04:00, so those of one day share their dueAt.
          ..orderBy([
            OrderingTerm.asc(reviewStates.dueAt),
            OrderingTerm.desc(reviewStates.isWeak),
          ])
          ..limit(limit);

    final results = await query.get();
    return results.map((row) => row.readTable(questions)).toList();
  }

  Future<List<Question>> getWeakPracticeCards(
    int limit,
    List<int> excludeIds, {
    int? packId,
    int? topicId,
  }) async {
    final query =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
            ),
          ])
          ..where(questions.isActive.equals(true))
          ..where(reviewStates.isWeak.equals(true))
          ..where(reviewStates.isSuspended.equals(false));

    if (excludeIds.isNotEmpty) {
      query.where(questions.id.isNotIn(excludeIds));
    }
    if (packId == null && topicId == null) query.where(inStudy);
    if (packId != null) query.where(questions.packId.equals(packId));
    if (topicId != null) query.where(questions.topicId.equals(topicId));

    // Note: Plan accuracy-window primary key sorting is deferred (requires subquery).
    // Uses lapses DESC as primary key and lastReviewedAt ASC as secondary tie-breaker.
    query
      ..orderBy([
        OrderingTerm.desc(reviewStates.lapses),
        OrderingTerm.asc(reviewStates.lastReviewedAt),
      ])
      ..limit(limit);

    final results = await query.get();
    return results.map((row) => row.readTable(questions)).toList();
  }

  /// The learner's own words first: behind a pack of 2,000 they would wait
  /// for months. Then the packs give one card each in turn, so that a large
  /// pack doesn't hold back the others (spec §13.10.1).
  Future<List<Question>> getNewCards(int limit) async {
    final own = await _freshCards(_isOwn, limit);
    final left = limit - own.length;
    if (left <= 0) return own;
    return [
      ...own,
      ...takeTurns([
        for (final packId in await _packsByTurn())
          await _freshCards(
            questions.packId.equals(packId) & _isOwn.not(),
            left,
          ),
      ], left),
    ];
  }

  /// New cards in the order of their pack, chapter and question.
  Future<List<Question>> _freshCards(Expression<bool> filter, int limit) {
    final query =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
              useColumns: false,
            ),
            innerJoin(
              topics,
              topics.id.equalsExp(questions.topicId),
              useColumns: false,
            ),
            innerJoin(
              packs,
              packs.id.equalsExp(questions.packId),
              useColumns: false,
            ),
          ])
          ..where(questions.isActive.equals(true))
          ..where(packs.isPaused.not())
          ..where(reviewStates.srsState.equals('fresh'))
          ..where(reviewStates.isSuspended.equals(false))
          ..where(filter)
          ..orderBy([
            OrderingTerm.asc(packs.importedAt),
            OrderingTerm.asc(topics.sortOrder),
            OrderingTerm.asc(questions.id),
          ])
          ..limit(limit);
    return query.map((row) => row.readTable(questions)).get();
  }

  /// Packs in study; the one whose last new card is the longest ago comes
  /// first, so the turn goes on in the next session and on the next day.
  Future<List<int>> _packsByTurn() async {
    final lastNew = reviewLog.reviewedAt.max();
    final query =
        selectOnly(reviewLog).join([
            innerJoin(
              questions,
              questions.id.equalsExp(reviewLog.questionId),
              useColumns: false,
            ),
          ])
          ..addColumns([questions.packId, lastNew])
          ..where(reviewLog.wasNew.equals(true))
          ..groupBy([questions.packId]);
    final lastNewOf = {
      for (final row in await query.get())
        row.read(questions.packId)!: row.read(lastNew)!,
    };
    final inTurn =
        await (select(packs)
              ..where((p) => p.isPaused.not())
              ..orderBy([
                (p) => OrderingTerm.asc(p.importedAt),
                (p) => OrderingTerm.asc(p.id),
              ]))
            .map((p) => p.id)
            .get();
    // Packs that never gave a new card first; ties keep the import order.
    final place = {for (final (i, id) in inTurn.indexed) id: i};
    return inTurn..sort((a, b) {
      final byTurn = (lastNewOf[a] ?? -1).compareTo(lastNewOf[b] ?? -1);
      return byTurn != 0 ? byTurn : place[a]!.compareTo(place[b]!);
    });
  }

  Future<int> getNewSeenToday(int startOfTodayMs) async {
    final countExp = reviewLog.id.count();
    final query = selectOnly(reviewLog)
      ..addColumns([countExp])
      ..where(reviewLog.wasNew.equals(true))
      ..where(reviewLog.reviewedAt.isBiggerOrEqualValue(startOfTodayMs));

    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  /// Counts review states of questions in study that their pack still has.
  JoinedSelectStatement<HasResultSet, dynamic> _countInStudy(
    Expression<int> countExp,
  ) =>
      selectOnly(reviewStates).join([
          innerJoin(
            questions,
            questions.id.equalsExp(reviewStates.questionId),
            useColumns: false,
          ),
        ])
        ..addColumns([countExp])
        ..where(questions.isActive.equals(true) & inStudy);

  Future<int> getDueCount(int endOfTodayMs) async {
    final countExp = reviewStates.questionId.count();
    final query = _countInStudy(countExp);
    query.where(
      reviewStates.dueAt.isSmallerOrEqualValue(endOfTodayMs) &
          reviewStates.isSuspended.equals(false) &
          reviewStates.srsState.isIn(['learning', 'relearning', 'review']),
    );
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  /// New questions the learner can still start today: what [dailyNewLimit]
  /// leaves, or fewer when the packs run out.
  Future<int> getNewLeftToday(int dailyNewLimit, int startOfTodayMs) async {
    final left = dailyNewLimit - await getNewSeenToday(startOfTodayMs);
    if (left <= 0) return 0;
    final countExp = reviewStates.questionId.count();
    final query = _countInStudy(countExp);
    query.where(
      reviewStates.srsState.equals('fresh') &
          reviewStates.isSuspended.equals(false),
    );
    final fresh = (await query.getSingle()).read(countExp) ?? 0;
    return fresh < left ? fresh : left;
  }

  /// Weak questions; with [dueByMs], only those due by then.
  Future<int> getWeakCount({int? dueByMs}) async {
    final countExp = reviewStates.questionId.count();
    final query = _countInStudy(countExp);
    query.where(
      reviewStates.isWeak.equals(true) & reviewStates.isSuspended.equals(false),
    );
    if (dueByMs != null) {
      query.where(reviewStates.dueAt.isSmallerOrEqualValue(dueByMs));
    }
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  Future<int> getWeakCountForIds(List<int> questionIds) async {
    if (questionIds.isEmpty) return 0;
    final countExp = reviewStates.questionId.count();
    final query = _countInStudy(countExp);
    query.where(
      reviewStates.questionId.isIn(questionIds) &
          reviewStates.isWeak.equals(true),
    );
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  Future<void> ensureReviewStatesExist() async {
    await customStatement('''
      INSERT INTO review_states (question_id, srs_state)
      SELECT id, 'fresh' FROM questions 
      WHERE id NOT IN (SELECT question_id FROM review_states)
    ''');
  }

  /// Questions for practice in a chosen scope (spec §13.13): the ones due
  /// before [dueBeforeMs] first, then weak ones, then those not seen for the
  /// longest time. Unseen questions fill what is left, only when [includeNew].
  Future<List<Question>> getCustomPracticeCards(
    int limit, {
    required int dueBeforeMs,
    int? packId,
    int? topicId,
    bool includeNew = false,
  }) async {
    await ensureReviewStatesExist();

    JoinedSelectStatement<HasResultSet, dynamic> inScope() {
      final query = select(questions).join([
        innerJoin(
          reviewStates,
          reviewStates.questionId.equalsExp(questions.id),
          useColumns: false,
        ),
        innerJoin(
          topics,
          topics.id.equalsExp(questions.topicId),
          useColumns: false,
        ),
      ])..where(questions.isActive & reviewStates.isSuspended.not());
      if (packId == null && topicId == null) query.where(inStudy);
      if (packId != null) query.where(questions.packId.equals(packId));
      if (topicId != null) query.where(questions.topicId.equals(topicId));
      return query;
    }

    final seen =
        await (inScope()
              ..where(reviewStates.srsState.equals('fresh').not())
              ..orderBy([
                OrderingTerm.desc(
                  reviewStates.dueAt.isSmallerThanValue(dueBeforeMs),
                ),
                OrderingTerm.desc(reviewStates.isWeak),
                OrderingTerm.asc(reviewStates.lastReviewedAt),
              ])
              ..limit(limit))
            .map((row) => row.readTable(questions))
            .get();
    if (!includeNew || seen.length >= limit) return seen;

    final unseen =
        await (inScope()
              ..where(reviewStates.srsState.equals('fresh'))
              ..orderBy([
                OrderingTerm.desc(_isOwn),
                OrderingTerm.asc(questions.packId),
                OrderingTerm.asc(topics.sortOrder),
                OrderingTerm.asc(questions.id),
              ])
              ..limit(limit - seen.length))
            .map((row) => row.readTable(questions))
            .get();
    return [...seen, ...unseen];
  }

  Future<List<Question>> getQuestionsByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final query =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
            ),
          ])
          ..where(questions.id.isIn(ids))
          ..where(questions.isActive.equals(true))
          ..where(reviewStates.isSuspended.equals(false));

    final results = await query.get();
    return results.map((row) => row.readTable(questions)).toList();
  }

  Future<void> recordAnswerStats({
    required String dateKey,
    required bool isCorrect,
    required bool wasNew,
    required int responseMs,
    required int xpEarned,
  }) async {
    await transaction(() async {
      final stat = await (select(
        dailyStats,
      )..where((t) => t.dateKey.equals(dateKey))).getSingleOrNull();

      if (stat == null) {
        await into(dailyStats).insert(
          DailyStatsCompanion.insert(
            dateKey: dateKey,
            reviewsDone: const Value(1),
            correctDone: Value(isCorrect ? 1 : 0),
            newSeen: Value(wasNew ? 1 : 0),
            timeMs: Value(responseMs),
            xpEarned: Value(xpEarned),
          ),
        );
      } else {
        await (update(
          dailyStats,
        )..where((t) => t.dateKey.equals(dateKey))).write(
          DailyStatsCompanion(
            reviewsDone: Value(stat.reviewsDone + 1),
            correctDone: Value(stat.correctDone + (isCorrect ? 1 : 0)),
            newSeen: Value(stat.newSeen + (wasNew ? 1 : 0)),
            timeMs: Value(stat.timeMs + responseMs),
            xpEarned: Value(stat.xpEarned + xpEarned),
          ),
        );
      }
    });
  }

  /// All XP so far. The daily rows are its only record, so every screen shows
  /// the same total (audit C-36).
  Future<int> getLifetimeXp() async {
    final sum = dailyStats.xpEarned.sum();
    final row = await (selectOnly(dailyStats)..addColumns([sum])).getSingle();
    return row.read(sum) ?? 0;
  }

  /// Adds bonus XP to the day of the last answer, also when the study day has
  /// changed since. Bonus XP is not an answer, so no review or accuracy
  /// counter moves (audit C-07).
  Future<void> addBonusXp(int xp) async {
    await customUpdate(
      'UPDATE daily_stats SET xp_earned = xp_earned + ? WHERE date_key = '
      '(SELECT MAX(date_key) FROM daily_stats WHERE reviews_done > 0)',
      variables: [Variable.withInt(xp)],
      updates: {dailyStats},
      updateKind: UpdateKind.update,
    );
  }

  Future<Session?> getActiveSession() async {
    final query = select(sessions)
      ..where((t) => t.state.equals(SessionRowState.active.name))
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
      ..limit(1);
    return await query.getSingleOrNull();
  }

  Future<void> abandonStaleSessions(int olderThanMs, int nowMs) async {
    await (update(sessions)..where(
          (t) =>
              t.state.equals(SessionRowState.active.name) &
              t.startedAt.isSmallerThanValue(olderThanMs),
        ))
        .write(
          SessionsCompanion(
            state: Value(SessionRowState.abandoned.name),
            endedAt: Value(nowMs),
          ),
        );
  }
}
