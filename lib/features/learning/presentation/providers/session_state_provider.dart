import 'dart:async' show unawaited;
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/weakness.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';
// F9-12: Trigger Android home-screen widget refresh after session ends.
import 'package:qe_edu/features/widget/data/android_widget_updater.dart';

enum SessionStatus { loading, answering, revealed, finished, abandoned }

class SessionState {
  final SessionStatus status;
  final List<Question> queue;
  final int currentIndex;
  final DateTime? questionStartTime;
  final bool? isCurrentlyCorrect;
  final int answeredCount;
  final int correctCount;
  final int finalXp;
  final int streakAtStart;
  final int xpTotalBefore;
  final bool wasGoalMetAtStart;
  final int baseXpEarnedInSession;

  final int initialQueueLength;
  final List<QuestionReviewItem> userResponses;
  final List<int>? lastSelectedIndices;
  final bool isSingleRun;

  const SessionState({
    required this.status,
    required this.queue,
    this.currentIndex = 0,
    this.questionStartTime,
    this.isCurrentlyCorrect,
    this.answeredCount = 0,
    this.correctCount = 0,
    this.finalXp = 0,
    this.streakAtStart = 0,
    this.xpTotalBefore = 0,
    this.wasGoalMetAtStart = false,
    this.baseXpEarnedInSession = 0,
    this.initialQueueLength = 0,
    this.userResponses = const [],
    this.lastSelectedIndices,
    this.isSingleRun = false,
  });

  SessionState copyWith({
    SessionStatus? status,
    List<Question>? queue,
    int? currentIndex,
    DateTime? questionStartTime,
    bool? isCurrentlyCorrect,
    int? answeredCount,
    int? correctCount,
    int? finalXp,
    int? streakAtStart,
    int? xpTotalBefore,
    bool? wasGoalMetAtStart,
    int? baseXpEarnedInSession,
    int? initialQueueLength,
    List<QuestionReviewItem>? userResponses,
    List<int>? lastSelectedIndices,
    bool? isSingleRun,
  }) {
    return SessionState(
      status: status ?? this.status,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      questionStartTime: questionStartTime ?? this.questionStartTime,
      isCurrentlyCorrect: isCurrentlyCorrect ?? this.isCurrentlyCorrect,
      answeredCount: answeredCount ?? this.answeredCount,
      correctCount: correctCount ?? this.correctCount,
      finalXp: finalXp ?? this.finalXp,
      streakAtStart: streakAtStart ?? this.streakAtStart,
      xpTotalBefore: xpTotalBefore ?? this.xpTotalBefore,
      wasGoalMetAtStart: wasGoalMetAtStart ?? this.wasGoalMetAtStart,
      baseXpEarnedInSession:
          baseXpEarnedInSession ?? this.baseXpEarnedInSession,
      initialQueueLength: initialQueueLength ?? this.initialQueueLength,
      userResponses: userResponses ?? this.userResponses,
      lastSelectedIndices: lastSelectedIndices ?? this.lastSelectedIndices,
      isSingleRun: isSingleRun ?? this.isSingleRun,
    );
  }

  Question? get currentQuestion =>
      (currentIndex >= 0 && currentIndex < queue.length)
      ? queue[currentIndex]
      : null;

  int get remainingCount => queue.length - currentIndex;

  int get totalQuestions =>
      initialQueueLength > 0 ? initialQueueLength : queue.length;

  int get retryCount =>
      (queue.length > totalQuestions) ? (queue.length - totalQuestions) : 0;

  int get learnedCount => (currentIndex - retryCount).clamp(0, totalQuestions);

  double get progress =>
      queue.isEmpty ? 0.0 : (currentIndex / queue.length).clamp(0.0, 1.0);
}

class SessionStateNotifier extends StateNotifier<SessionState> {
  final QeDatabase db;
  final SrsConfig config;
  final SessionQueueBuilder queueBuilder;
  final QeSREngine engine;
  final GradeDeriver gradeDeriver;
  final StreakEngine streakEngine;
  final AchievementEngine achievementEngine;
  final SessionArgs args;
  final Clock clock;

  SessionStateNotifier({
    required this.db,
    required this.config,
    required this.queueBuilder,
    required this.engine,
    required this.gradeDeriver,
    required this.streakEngine,
    required this.achievementEngine,
    required this.args,
    required this.clock,
  }) : super(const SessionState(status: SessionStatus.loading, queue: [])) {
    _init();
  }

  /// Id of the Sessions row backing this run; null only while loading or
  /// when the queue was empty (no session row is created in that case).
  int? _sessionId;

  Future<void> _init() async {
    List<Question> queue = [];
    int initialAnsweredCount = 0;
    int initialCorrectCount = 0;
    int initialQueueLength = 0;

    if (args.resumeSessionId != null) {
      final sessionRow = await (db.select(
        db.sessions,
      )..where((t) => t.id.equals(args.resumeSessionId!))).getSingleOrNull();
      if (sessionRow != null && sessionRow.state == 'active') {
        _sessionId = sessionRow.id;
        initialAnsweredCount = sessionRow.answeredCount;
        initialCorrectCount = sessionRow.correctCount;
        initialQueueLength = sessionRow.plannedCount;

        if (sessionRow.queueJson.isNotEmpty) {
          final decoded = jsonDecode(sessionRow.queueJson) as List;
          final qids = decoded.cast<int>();
          if (qids.isNotEmpty) {
            final qRows = await (db.select(
              db.questions,
            )..where((t) => t.id.isIn(qids))).get();
            // Maintain queue order
            final qMap = {for (var q in qRows) q.id: q};
            queue = qids.map((id) => qMap[id]).whereType<Question>().toList();
          }
        }
      } else {
        // Fallback if session is missing or abandoned
        queue = await queueBuilder.buildDailyQueue(clock.now());
        initialQueueLength = queue.length;
      }
    } else {
      if (args.mode == 'weak') {
        queue = await queueBuilder.buildWeakQueue(args.limit ?? 20);
      } else if (args.mode == 'custom') {
        queue = await queueBuilder.buildCustomQueue(
          args.limit ?? 20,
          clock.now(),
          packId: args.packId,
          topicId: args.topicId,
          includeNew: args.includeNew,
        );
      } else {
        queue = await queueBuilder.buildDailyQueue(clock.now());
      }
      initialQueueLength = queue.length;
    }

    if (queue.isEmpty) {
      state = state.copyWith(status: SessionStatus.finished, queue: queue);
    } else {
      final now = clock.now();
      final todayKey = dateKey(now);
      final stat = await (db.select(
        db.dailyStats,
      )..where((t) => t.dateKey.equals(todayKey))).getSingleOrNull();
      final wasGoalMetAtStart = stat?.goalMet ?? false;

      final streakRow = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
      final streakAtStart = int.tryParse(streakRow?.value ?? '0') ?? 0;

      final xpTotalRow = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('xp_total'))).getSingleOrNull();
      final xpTotalBefore = int.tryParse(xpTotalRow?.value ?? '0') ?? 0;

      _sessionId ??= await db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              startedAt: now.millisecondsSinceEpoch,
              mode: args.mode,
              state: 'active',
              queueJson: jsonEncode(queue.map((q) => q.id).toList()),
              plannedCount: Value(queue.length),
            ),
          );

      state = state.copyWith(
        status: SessionStatus.answering,
        queue: queue,
        currentIndex: initialAnsweredCount,
        answeredCount: initialAnsweredCount,
        correctCount: initialCorrectCount,
        questionStartTime: now,
        wasGoalMetAtStart: wasGoalMetAtStart,
        streakAtStart: streakAtStart,
        xpTotalBefore: xpTotalBefore,
        initialQueueLength: initialQueueLength,
        isSingleRun: args.disableSrsRepeats,
      );
    }
  }

  void reveal(bool isCorrect, {List<int>? selectedIndices}) {
    if (state.status == SessionStatus.answering) {
      state = state.copyWith(
        status: SessionStatus.revealed,
        isCurrentlyCorrect: isCorrect,
        lastSelectedIndices: selectedIndices,
      );
    }
  }

  Future<void> answer() async {
    if (state.status != SessionStatus.revealed) return;
    final isCorrect = state.isCurrentlyCorrect ?? false;

    final q = state.currentQuestion;
    if (q == null) return;

    final now = clock.now();
    final responseMs = now
        .difference(state.questionStartTime ?? now)
        .inMilliseconds;

    // Get old state
    final oldStateRow = await (db.select(
      db.reviewStates,
    )..where((t) => t.questionId.equals(q.id))).getSingleOrNull();
    final oldSnapshot = oldStateRow != null
        ? ReviewSnapshot(
            srsState: SrsState.values.firstWhere(
              (e) => e.name == oldStateRow.srsState,
              orElse: () => SrsState.fresh,
            ),
            learningStep: oldStateRow.learningStep,
            ease: oldStateRow.ease,
            intervalDays: oldStateRow.intervalDays,
            dueAt: oldStateRow.dueAt,
            repetitions: oldStateRow.repetitions,
            lapses: oldStateRow.lapses,
            consecutiveCorrect: oldStateRow.consecutiveCorrect,
          )
        : const ReviewSnapshot(srsState: SrsState.fresh);

    final grade = gradeDeriver.deriveGrade(
      isCorrect: isCorrect,
      responseMs: responseMs,
      beforeState: oldSnapshot,
    );

    final newSnapshot = engine.processAnswer(
      state: oldSnapshot,
      grade: grade,
      now: now,
      questionUid: q.questionUid,
    );

    // C1: Run WeaknessDetector
    final recentLogs =
        await (db.select(db.reviewLog)
              ..where((t) => t.questionId.equals(q.id))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.reviewedAt,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(config.weakAccuracyWindow - 1))
            .get();

    final recentAccuracy = recentLogs
        .map((l) => l.wasCorrect)
        .toList()
        .reversed
        .toList();
    recentAccuracy.add(isCorrect);

    final detector = WeaknessDetector(config);
    final wasWeak = oldStateRow?.isWeak ?? false;
    final detectorWeak = detector.isWeak(
      currentState: newSnapshot,
      recentAccuracy: recentAccuracy,
    );

    bool isNowWeak;
    if (isCorrect && newSnapshot.consecutiveCorrect >= config.weakCureStreak) {
      // 1. Cure rule wins over detection (3 consecutive correct clears weak flag)
      isNowWeak = false;
    } else if (detectorWeak) {
      // 2. Fresh detection sets weak flag
      isNowWeak = true;
    } else {
      // 3. Carry-over preserves existing flag (including manual flags)
      isNowWeak = wasWeak;
    }

    final cured = wasWeak && !isNowWeak && isCorrect;

    final wasNew = oldSnapshot.srsState == SrsState.fresh;
    final answerXp = XpEngine.calculateAnswerXp(
      grade: grade,
      wasNew: wasNew,
      isWeak: wasWeak,
      isNowCorrect: isCorrect,
      isCuringWeakness: cured,
    );
    final keyForDate = dateKey(now);

    // FR-L2: Emit 'learning' review-kind for cards in acquisition phases (fresh, learning, relearning).
    // In non-daily modes, answers stay 'learning' if in acquisition phases (real acquisition work),
    // otherwise non-daily reviews emit 'extra'.
    String reviewKind;
    final isAcquisitionState =
        oldSnapshot.srsState == SrsState.fresh ||
        oldSnapshot.srsState == SrsState.learning ||
        oldSnapshot.srsState == SrsState.relearning;

    if (isAcquisitionState) {
      reviewKind = 'learning';
    } else if (args.mode == 'daily') {
      final isDue =
          oldSnapshot.dueAt != null &&
          oldSnapshot.dueAt! <= now.millisecondsSinceEpoch;
      reviewKind = isDue ? 'scheduled' : 'extra';
    } else {
      reviewKind = 'extra';
    }

    bool goalNewlyMet = false;

    // Write to DB transactionally
    await db.transaction(() async {
      // C4: Use Companion for partial update to preserve flags like isSuspended
      await db
          .into(db.reviewStates)
          .insertOnConflictUpdate(
            ReviewStatesCompanion.insert(
              questionId: Value(q.id),
              srsState: newSnapshot.srsState.name,
              learningStep: Value(newSnapshot.learningStep),
              ease: Value(newSnapshot.ease),
              intervalDays: Value(newSnapshot.intervalDays),
              dueAt: Value(newSnapshot.dueAt),
              repetitions: Value(newSnapshot.repetitions),
              lapses: Value(newSnapshot.lapses),
              consecutiveCorrect: Value(newSnapshot.consecutiveCorrect),
              isWeak: Value(isNowWeak),
              weakSetAt: (isNowWeak && !wasWeak)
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
        responseMs: responseMs.clamp(0, 120000), // Cap at 120s
        xpEarned: answerXp,
      );

      final xpTotalRow = await (db.select(
        db.appMeta,
      )..where((t) => t.key.equals('xp_total'))).getSingleOrNull();
      int currentTotalXp = int.tryParse(xpTotalRow?.value ?? '0') ?? 0;
      await db
          .into(db.appMeta)
          .insertOnConflictUpdate(
            AppMetaEntry(
              key: 'xp_total',
              value: (currentTotalXp + answerXp).toString(),
            ),
          );

      goalNewlyMet = await streakEngine.evaluateGoalAfterReview(
        keyForDate,
        now.millisecondsSinceEpoch,
      );

      if (goalNewlyMet) {
        await db.learningDao.recordAnswerStats(
          dateKey: keyForDate,
          isCorrect: false,
          wasNew: false,
          responseMs: 0,
          xpEarned: 30,
        );
        currentTotalXp += 30;
        await db
            .into(db.appMeta)
            .insertOnConflictUpdate(
              AppMetaEntry(key: 'xp_total', value: currentTotalXp.toString()),
            );
      }

      if (cured) {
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
              questionId: q.id,
              sessionId: _sessionId!,
              reviewedAt: now.millisecondsSinceEpoch,
              wasCorrect: isCorrect,
              grade: grade.name,
              responseMs: responseMs,
              wasNew: wasNew,
              reviewKind: reviewKind,
              stateBefore: Value(oldSnapshot.srsState.name),
              stateAfter: Value(newSnapshot.srsState.name),
            ),
          );
    });

    // Advance queue or repeat if failed/stepped
    final List<Question> updatedQueue = List.from(state.queue);

    if (!args.disableSrsRepeats) {
      if (newSnapshot.srsState == SrsState.learning ||
          newSnapshot.srsState == SrsState.relearning) {
        if (newSnapshot.dueAt != null &&
            newSnapshot.dueAt! <=
                now.millisecondsSinceEpoch + 1440 * 60 * 1000) {
          // H2 Fix: Insert at currentIndex + gap
          final gap = config.sameSessionGapCards;
          final insertIndex = (state.currentIndex + 1 + gap)
              .clamp(0, updatedQueue.length)
              .toInt();
          updatedQueue.insert(insertIndex, q);
        }
      }
    }

    final reviewItem = QuestionReviewItem(
      question: q,
      isCorrect: isCorrect,
      selectedIndices: state.lastSelectedIndices ?? const [],
      responseMs: responseMs,
    );
    final updatedResponses = List<QuestionReviewItem>.from(state.userResponses)
      ..add(reviewItem);

    final newBaseXp =
        state.baseXpEarnedInSession + answerXp + (goalNewlyMet ? 30 : 0);
    final nextIndex = state.currentIndex + 1;
    final newAnsweredCount = state.answeredCount + 1;
    final newCorrectCount = state.correctCount + (isCorrect ? 1 : 0);

    // H1 Fix: update session row per answer
    if (_sessionId != null) {
      await (db.update(
        db.sessions,
      )..where((t) => t.id.equals(_sessionId!))).write(
        SessionsCompanion(
          queueJson: Value(jsonEncode(updatedQueue.map((q) => q.id).toList())),
          answeredCount: Value(newAnsweredCount),
          correctCount: Value(newCorrectCount),
          xpEarned: Value(newBaseXp),
        ),
      );
    }

    if (nextIndex >= updatedQueue.length) {
      int finalSessionXp = newBaseXp;

      if (_sessionId != null) {
        final streakRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
        final currentStreak = int.tryParse(streakRow?.value ?? '0') ?? 0;

        finalSessionXp = XpEngine.calculateSessionXp(
          baseAnswerXpTotal: newBaseXp,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: false,
          currentStreak: currentStreak,
        );

        final delta = finalSessionXp - newBaseXp;

        if (delta > 0) {
          await db.transaction(() async {
            final ds = await (db.select(
              db.dailyStats,
            )..where((t) => t.dateKey.equals(keyForDate))).getSingleOrNull();
            if (ds != null) {
              await (db.update(
                db.dailyStats,
              )..where((t) => t.dateKey.equals(keyForDate))).write(
                DailyStatsCompanion(xpEarned: Value(ds.xpEarned + delta)),
              );
            }
            final xpTotalRow = await (db.select(
              db.appMeta,
            )..where((t) => t.key.equals('xp_total'))).getSingleOrNull();
            final int currentTotalXp =
                int.tryParse(xpTotalRow?.value ?? '0') ?? 0;
            await db
                .into(db.appMeta)
                .insertOnConflictUpdate(
                  AppMetaEntry(
                    key: 'xp_total',
                    value: (currentTotalXp + delta).toString(),
                  ),
                );
          });
        }

        await (db.update(
          db.sessions,
        )..where((t) => t.id.equals(_sessionId!))).write(
          SessionsCompanion(
            state: const Value('finished'),
            endedAt: Value(now.millisecondsSinceEpoch),
            xpEarned: Value(finalSessionXp),
          ),
        );

        // Evaluate session finish achievements
        final sessionRow = await (db.select(
          db.sessions,
        )..where((t) => t.id.equals(_sessionId!))).getSingleOrNull();
        final sessionDate = DateTime.fromMillisecondsSinceEpoch(
          sessionRow?.startedAt ?? now.millisecondsSinceEpoch,
        );
        final isBefore0900 = sessionDate.hour < 9;

        final logs = await (db.select(
          db.reviewLog,
        )..where((t) => t.sessionId.equals(_sessionId!))).get();
        final correctCount = logs.where((l) => l.wasCorrect).length;

        await achievementEngine.evaluateSessionFinish(
          logs.length,
          correctCount,
          isBefore0900,
        );

        final statsRepo = StatsRepository(db, clock);
        final lifetimeReviews = await statsRepo.getLifetimeReviews();
        final masteredCount = await statsRepo.getMasteredCount();
        final weakCuresRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('weak_cures_total'))).getSingleOrNull();
        final weakCures = int.tryParse(weakCuresRow?.value ?? '0') ?? 0;

        await achievementEngine.evaluateVolumeMetrics(
          lifetimeReviews: lifetimeReviews,
          lifetimeXp: finalSessionXp,
          masteredCount: masteredCount,
          weakCures: weakCures,
        );
      }
      state = state.copyWith(
        status: SessionStatus.finished,
        queue: updatedQueue,
        currentIndex: nextIndex,
        answeredCount: newAnsweredCount,
        correctCount: newCorrectCount,
        finalXp: finalSessionXp,
        baseXpEarnedInSession: newBaseXp,
        userResponses: updatedResponses,
        lastSelectedIndices: null,
      );
      // F9-12: Trigger immediate Android widget refresh (no-op on non-Android).
      unawaited(AndroidWidgetUpdater.refresh());
    } else {
      state = state.copyWith(
        status: SessionStatus.answering,
        queue: updatedQueue,
        currentIndex: nextIndex,
        answeredCount: newAnsweredCount,
        correctCount: newCorrectCount,
        questionStartTime: clock.now(),
        baseXpEarnedInSession: newBaseXp,
        userResponses: updatedResponses,
        lastSelectedIndices: null,
      );
    }
  }

  Future<void> abandon() async {
    if (_sessionId != null) {
      await (db.update(
        db.sessions,
      )..where((t) => t.id.equals(_sessionId!))).write(
        SessionsCompanion(
          state: const Value('abandoned'),
          endedAt: Value(clock.now().millisecondsSinceEpoch),
        ),
      );
    }
    state = state.copyWith(status: SessionStatus.abandoned);
    // F9-12: Widget refresh on abandon so due counts stay accurate.
    unawaited(AndroidWidgetUpdater.refresh());
  }

  Future<void> toggleWeakFlag() async {
    if (state.status != SessionStatus.answering || state.queue.isEmpty) return;
    final item = state.queue[state.currentIndex];
    final rs = await (db.select(
      db.reviewStates,
    )..where((t) => t.questionId.equals(item.id))).getSingleOrNull();
    if (rs != null) {
      await (db.update(db.reviewStates)
            ..where((t) => t.questionId.equals(item.id)))
          .write(ReviewStatesCompanion(isWeak: Value(!rs.isWeak)));
    }
  }
}

class SessionArgs {
  final String mode;
  final int? limit;
  final int? packId;
  final int? topicId;
  final bool includeNew;
  final bool disableSrsRepeats;
  final int? resumeSessionId;

  const SessionArgs({
    this.mode = 'daily',
    this.limit,
    this.packId,
    this.topicId,
    this.includeNew = false,
    this.disableSrsRepeats = false,
    this.resumeSessionId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionArgs &&
          runtimeType == other.runtimeType &&
          mode == other.mode &&
          limit == other.limit &&
          packId == other.packId &&
          topicId == other.topicId &&
          includeNew == other.includeNew &&
          disableSrsRepeats == other.disableSrsRepeats &&
          resumeSessionId == other.resumeSessionId;

  @override
  int get hashCode =>
      mode.hashCode ^
      limit.hashCode ^
      packId.hashCode ^
      topicId.hashCode ^
      includeNew.hashCode ^
      disableSrsRepeats.hashCode ^
      resumeSessionId.hashCode;
}

final sessionStateProvider = StateNotifierProvider.autoDispose
    .family<SessionStateNotifier, SessionState, SessionArgs>((ref, args) {
      final db = ref.watch(dbProvider);
      final config = ref.watch(srsConfigProvider);
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      final engine = QeSREngine(
        config: config,
        useGentleSteps: ref.watch(gentleStepsProvider),
      );
      final gradeDeriver = GradeDeriver(config);
      final streakEngine = ref.watch(streakEngineProvider);

      return SessionStateNotifier(
        db: db,
        config: config,
        queueBuilder: queueBuilder,
        engine: engine,
        gradeDeriver: gradeDeriver,
        streakEngine: streakEngine,
        achievementEngine: ref.watch(achievementEngineProvider),
        args: args,
        clock: ref.watch(clockProvider),
      );
    });
