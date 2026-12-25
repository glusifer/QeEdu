import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/answer_processor.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';

class SessionWriter {
  final QeDatabase db;
  final StreakEngine streakEngine;

  SessionWriter({required this.db, required this.streakEngine});

  /// Writes the result of an answer to the database transactionally.
  /// [inSameTransaction] runs last inside the same transaction (the caller's
  /// session-row update) and receives goalNewlyMet. Returns goalNewlyMet.
  Future<bool> writeAnswerOutcome({
    required Question question,
    required ReviewSnapshot oldSnapshot,
    required ReviewState? oldStateRow,
    required AnswerOutcome outcome,
    required bool isCorrect,
    required int responseMs,
    required DateTime now,
    required int sessionId,
    required bool wasWeak,
    Future<void> Function(bool goalNewlyMet)? inSameTransaction,
  }) async {
    final keyForDate = dateKey(now);
    final wasNew = oldSnapshot.srsState == SrsState.fresh;
    final storedMs = responseMs.clamp(0, 120000); // spec §13.4.2
    bool goalNewlyMet = false;

    await db.transaction(() async {
      await db
          .into(db.reviewStates)
          .insertOnConflictUpdate(
            ReviewStatesCompanion.insert(
              questionId: Value(question.id),
              srsState: outcome.next.srsState.name,
              learningStep: Value(outcome.next.learningStep),
              ease: Value(outcome.next.ease),
              intervalDays: Value(outcome.next.intervalDays),
              dueAt: Value(outcome.next.dueAt),
              repetitions: Value(outcome.next.repetitions),
              lapses: Value(outcome.next.lapses),
              consecutiveCorrect: Value(outcome.next.consecutiveCorrect),
              isWeak: Value(outcome.newWeak),
              weakSetAt: (outcome.newWeak && !wasWeak)
                  ? Value(now.millisecondsSinceEpoch)
                  : const Value.absent(),
              lastReviewedAt: Value(now.millisecondsSinceEpoch),
              firstLearnedAt: (oldStateRow?.firstLearnedAt == null && wasNew)
                  ? Value(now.millisecondsSinceEpoch)
                  : const Value.absent(),
            ),
          );

      await db.learningDao.recordAnswerStats(
        dateKey: keyForDate,
        isCorrect: isCorrect,
        wasNew: wasNew,
        responseMs: storedMs,
        xpEarned: outcome.answerXp,
      );

      final xpTotalRow = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('xp_total'))).getSingleOrNull();
      int currentTotalXp = int.tryParse(xpTotalRow?.value ?? '0') ?? 0;
      currentTotalXp += outcome.answerXp;

      await db
          .into(db.appMeta)
          .insertOnConflictUpdate(
            AppMetaEntry(key: 'xp_total', value: currentTotalXp.toString()),
          );

      goalNewlyMet = await streakEngine.evaluateGoalAfterReview(
        keyForDate,
        now.millisecondsSinceEpoch,
      );

      if (goalNewlyMet) {
        await db.learningDao.addBonusXp(dateKey: keyForDate, xp: 30);
        currentTotalXp += 30;
        await db
            .into(db.appMeta)
            .insertOnConflictUpdate(
              AppMetaEntry(key: 'xp_total', value: currentTotalXp.toString()),
            );
      }

      if (outcome.cured) {
        final weakCuresRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('weak_cures_total'))).getSingleOrNull();
        int weakCures = int.tryParse(weakCuresRow?.value ?? '0') ?? 0;
        weakCures++;
        await db
            .into(db.appMeta)
            .insertOnConflictUpdate(
              AppMetaEntry(
                key: 'weak_cures_total',
                value: weakCures.toString(),
              ),
            );
      }

      await db
          .into(db.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              questionId: question.id,
              sessionId: sessionId,
              reviewedAt: now.millisecondsSinceEpoch,
              wasCorrect: isCorrect,
              grade: outcome.grade.name,
              responseMs: storedMs,
              wasNew: wasNew,
              reviewKind: outcome.reviewKind,
              stateBefore: Value(oldSnapshot.srsState.name),
              stateAfter: Value(outcome.next.srsState.name),
              intervalBefore: Value(oldSnapshot.reviewInterval),
              intervalAfter: Value(outcome.next.reviewInterval),
              easeBefore: Value(oldSnapshot.ease),
              easeAfter: Value(outcome.next.ease),
            ),
          );

      await inSameTransaction?.call(goalNewlyMet);
    });

    return goalNewlyMet;
  }
}
