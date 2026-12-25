import 'package:drift/drift.dart';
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
          ..where(reviewStates.srsState.equals('review'))
          ..where(reviewStates.dueAt.isSmallerOrEqualValue(endOfTodayMs))
          ..where(reviewStates.isSuspended.equals(false))
          // Drift can't easily order by custom 'overdue days' derived column in pure dart API simply,
          // but ordering by dueAt ASC naturally puts the most overdue items first!
          ..orderBy([
            OrderingTerm.desc(reviewStates.isWeak),
            OrderingTerm.asc(reviewStates.dueAt),
          ])
          ..limit(limit);

    final results = await query.get();
    return results.map((row) => row.readTable(questions)).toList();
  }

  Future<List<Question>> getWeakPracticeCards(
    int limit,
    List<int> excludeIds, {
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
    if (topicId != null) {
      query.where(questions.topicId.equals(topicId));
    }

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

  Future<List<Question>> getNewCards(int limit) async {
    // Need to order by pack importedAt ASC, topic sortOrder, question ID
    final query =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
            ),
            innerJoin(topics, topics.id.equalsExp(questions.topicId)),
            innerJoin(packs, packs.id.equalsExp(questions.packId)),
          ])
          ..where(questions.isActive.equals(true))
          ..where(reviewStates.srsState.equals('fresh'))
          ..where(reviewStates.isSuspended.equals(false))
          ..orderBy([
            OrderingTerm.asc(packs.importedAt),
            OrderingTerm.asc(topics.sortOrder),
            OrderingTerm.asc(questions.id),
          ])
          ..limit(limit);

    final results = await query.get();
    return results.map((row) => row.readTable(questions)).toList();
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

  /// Counts review states of questions their pack still has.
  JoinedSelectStatement<HasResultSet, dynamic> _countActive(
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
        ..where(questions.isActive.equals(true));

  Future<int> getDueCount(int endOfTodayMs) async {
    final countExp = reviewStates.questionId.count();
    final query = _countActive(countExp);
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
    final query = _countActive(countExp);
    query.where(
      reviewStates.srsState.equals('fresh') &
          reviewStates.isSuspended.equals(false),
    );
    final fresh = (await query.getSingle()).read(countExp) ?? 0;
    return fresh < left ? fresh : left;
  }

  Future<int> getWeakCount() async {
    final countExp = reviewStates.questionId.count();
    final query = _countActive(countExp);
    query.where(
      reviewStates.isWeak.equals(true) & reviewStates.isSuspended.equals(false),
    );
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  Future<int> getWeakCountForIds(List<int> questionIds) async {
    if (questionIds.isEmpty) return 0;
    final countExp = reviewStates.questionId.count();
    final query = _countActive(countExp);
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

  Future<List<Question>> getCustomPracticeCards(
    int limit,
    int remainingNew, {
    int? packId,
    int? topicId,
    bool includeNew = false,
  }) async {
    await ensureReviewStatesExist();

    // 1. Fetch reviewed cards
    final qReviewed =
        select(questions).join([
            innerJoin(
              reviewStates,
              reviewStates.questionId.equalsExp(questions.id),
            ),
          ])
          ..where(questions.isActive.equals(true))
          ..where(reviewStates.srsState.isNotIn(['fresh']))
          ..where(reviewStates.isSuspended.equals(false));

    if (packId != null) qReviewed.where(questions.packId.equals(packId));
    if (topicId != null) qReviewed.where(questions.topicId.equals(topicId));
    qReviewed.limit(limit);

    final reviewedRows = await qReviewed.get();
    final result = reviewedRows.map((r) => r.readTable(questions)).toList();

    // For explicit custom practice, exempt new cards from the daily cap
    // ONLY when includeNew is user-enabled in setup. Silent fallbacks cap at remainingNew.
    final bool allowUnlimitedNew = includeNew;
    final effectiveMaxNew = allowUnlimitedNew
        ? (limit - result.length)
        : (remainingNew > 0 ? remainingNew : 0);

    if (result.length < limit && effectiveMaxNew > 0) {
      final takeNew = (limit - result.length < effectiveMaxNew)
          ? (limit - result.length)
          : effectiveMaxNew;

      final qNew =
          select(questions).join([
              innerJoin(
                reviewStates,
                reviewStates.questionId.equalsExp(questions.id),
              ),
            ])
            ..where(questions.isActive.equals(true))
            ..where(reviewStates.srsState.equals('fresh'))
            ..where(reviewStates.isSuspended.equals(false));

      if (packId != null) qNew.where(questions.packId.equals(packId));
      if (topicId != null) qNew.where(questions.topicId.equals(topicId));
      qNew.limit(takeNew);

      final newRows = await qNew.get();
      result.addAll(newRows.map((r) => r.readTable(questions)));
    }

    // 3. Fallback A: Fetch non-suspended cards (excluding fresh cards unless allowUnlimitedNew is true)
    if (result.length < limit) {
      final existingIds = result.map((q) => q.id).toList();
      final qAny =
          select(questions).join([
              innerJoin(
                reviewStates,
                reviewStates.questionId.equalsExp(questions.id),
              ),
            ])
            ..where(questions.isActive.equals(true))
            ..where(reviewStates.isSuspended.equals(false));

      if (!allowUnlimitedNew) {
        qAny.where(reviewStates.srsState.isNotIn(['fresh']));
      }

      if (existingIds.isNotEmpty) {
        qAny.where(questions.id.isNotIn(existingIds));
      }
      if (packId != null) qAny.where(questions.packId.equals(packId));
      if (topicId != null) qAny.where(questions.topicId.equals(topicId));
      qAny.limit(limit - result.length);

      final anyRows = await qAny.get();
      result.addAll(anyRows.map((r) => r.readTable(questions)));
    }

    // 4. Fallback B (Unlimited Practice Guarantee):
    // If result is empty or still below limit, pull non-suspended cards in scope (even if in result)
    // so the user can always practice as much as they want!
    if (result.length < limit) {
      final qAllInScope =
          select(questions).join([
              innerJoin(
                reviewStates,
                reviewStates.questionId.equalsExp(questions.id),
              ),
            ])
            ..where(questions.isActive.equals(true))
            ..where(reviewStates.isSuspended.equals(false));

      if (!allowUnlimitedNew) {
        qAllInScope.where(reviewStates.srsState.isNotIn(['fresh']));
      }

      if (packId != null) qAllInScope.where(questions.packId.equals(packId));
      if (topicId != null) qAllInScope.where(questions.topicId.equals(topicId));
      qAllInScope.limit(limit);

      final allInScopeRows = await qAllInScope.get();
      final pool = allInScopeRows.map((r) => r.readTable(questions)).toList();

      if (pool.isNotEmpty) {
        if (result.isEmpty) {
          result.addAll(pool);
        } else {
          final existingIds = result.map((q) => q.id).toSet();
          for (final q in pool) {
            if (!existingIds.contains(q.id)) {
              result.add(q);
              existingIds.add(q.id);
              if (result.length >= limit) break;
            }
          }
        }
      }
    }

    return result;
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

  /// Adds bonus XP to a day that already has answers. Bonus XP is not an
  /// answer, so no review or accuracy counter moves (audit C-07).
  Future<void> addBonusXp({required String dateKey, required int xp}) async {
    await customUpdate(
      'UPDATE daily_stats SET xp_earned = xp_earned + ? WHERE date_key = ?',
      variables: [Variable.withInt(xp), Variable.withString(dateKey)],
      updates: {dailyStats},
      updateKind: UpdateKind.update,
    );
  }

  Future<Session?> getActiveSession() async {
    final query = select(sessions)
      ..where((t) => t.state.equals('active'))
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
      ..limit(1);
    return await query.getSingleOrNull();
  }

  Future<void> abandonStaleSessions(int olderThanMs, int nowMs) async {
    await (update(sessions)..where(
          (t) =>
              t.state.equals('active') &
              t.startedAt.isSmallerThanValue(olderThanMs),
        ))
        .write(
          SessionsCompanion(
            state: const Value('abandoned'),
            endedAt: Value(nowMs),
          ),
        );
  }
}
