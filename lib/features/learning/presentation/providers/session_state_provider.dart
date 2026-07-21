import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';

enum SessionStatus {
  loading,
  answering,
  revealed,
  finished,
}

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
    );
  }

  Question? get currentQuestion => 
      (currentIndex >= 0 && currentIndex < queue.length) ? queue[currentIndex] : null;
      
  int get remainingCount => queue.length - currentIndex;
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

  SessionStateNotifier({
    required this.db,
    required this.config,
    required this.queueBuilder,
    required this.engine,
    required this.gradeDeriver,
    required this.streakEngine,
    required this.achievementEngine,
    required this.args,
  }) : super(const SessionState(status: SessionStatus.loading, queue: [])) {
    _init();
  }

  /// Id of the Sessions row backing this run; null only while loading or
  /// when the queue was empty (no session row is created in that case).
  int? _sessionId;

  Future<void> _init() async {
    List<Question> queue = [];
    if (args.mode == 'weak') {
      queue = await queueBuilder.buildWeakQueue(args.limit ?? 20);
    } else if (args.mode == 'custom') {
      queue = await queueBuilder.buildCustomQueue(args.limit ?? 20, packId: args.packId, topicId: args.topicId);
    } else {
      queue = await queueBuilder.buildDailyQueue(DateTime.now());
    }

    if (queue.isEmpty) {
      state = state.copyWith(status: SessionStatus.finished, queue: queue);
    } else {
      _sessionId = await db.into(db.sessions).insert(SessionsCompanion.insert(
            startedAt: DateTime.now().millisecondsSinceEpoch,
            mode: args.mode,
            state: 'active',
            queueJson: '[${queue.map((q) => q.id).join(',')}]',
            plannedCount: Value(queue.length),
          ));
      state = state.copyWith(
        status: SessionStatus.answering,
        queue: queue,
        questionStartTime: DateTime.now(),
      );
    }
  }

  void reveal(bool isCorrect) {
    if (state.status == SessionStatus.answering) {
      state = state.copyWith(status: SessionStatus.revealed, isCurrentlyCorrect: isCorrect);
    }
  }

  Future<void> answer() async {
    if (state.status != SessionStatus.revealed) return;
    final isCorrect = state.isCurrentlyCorrect ?? false;

    final q = state.currentQuestion;
    if (q == null) return;

    final now = DateTime.now();
    final responseMs = now.difference(state.questionStartTime ?? now).inMilliseconds;

    // Get old state
    final oldStateRow = await (db.select(db.reviewStates)..where((t) => t.questionId.equals(q.id))).getSingleOrNull();
    final oldSnapshot = oldStateRow != null ? ReviewSnapshot(
      srsState: SrsState.values.firstWhere((e) => e.name == oldStateRow.srsState, orElse: () => SrsState.fresh),
      learningStep: oldStateRow.learningStep,
      ease: oldStateRow.ease,
      intervalDays: oldStateRow.intervalDays,
      dueAt: oldStateRow.dueAt,
      repetitions: oldStateRow.repetitions,
      lapses: oldStateRow.lapses,
      consecutiveCorrect: oldStateRow.consecutiveCorrect,
    ) : const ReviewSnapshot(srsState: SrsState.fresh);

    final grade = gradeDeriver.deriveGrade(
      isCorrect: isCorrect, 
      responseMs: responseMs, 
      beforeState: oldSnapshot
    );

    final newSnapshot = engine.processAnswer(
      state: oldSnapshot,
      grade: grade,
      now: now,
      questionUid: q.questionUid,
    );

    // Write to DB transactionally
    await db.transaction(() async {
      await db.into(db.reviewStates).insertOnConflictUpdate(ReviewState(
        questionId: q.id,
        srsState: newSnapshot.srsState.name,
        learningStep: newSnapshot.learningStep,
        ease: newSnapshot.ease,
        intervalDays: newSnapshot.intervalDays,
        dueAt: newSnapshot.dueAt,
        repetitions: newSnapshot.repetitions,
        lapses: newSnapshot.lapses,
        consecutiveCorrect: newSnapshot.consecutiveCorrect,
        isWeak: false, // Update with weak detector later
        isSuspended: false,
        lastReviewedAt: now.millisecondsSinceEpoch,
        firstLearnedAt: oldStateRow?.firstLearnedAt ?? (oldSnapshot.srsState == SrsState.fresh ? now.millisecondsSinceEpoch : null),
      ));

      final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      int xp = isCorrect ? 10 : 2;
      final wasNew = oldSnapshot.srsState == SrsState.fresh;
      if (isCorrect && wasNew) xp += 2;
      // Weak fix XP (+5) could be added here later

      await db.learningDao.recordAnswerStats(
        dateKey: dateKey,
        isCorrect: isCorrect,
        wasNew: wasNew,
        responseMs: responseMs.clamp(0, 120000), // Cap at 120s
        xpEarned: xp,
      );

      await streakEngine.evaluateGoalAfterReview(dateKey, now.millisecondsSinceEpoch);

      await db.into(db.reviewLog).insert(ReviewLogCompanion.insert(
        questionId: q.id,
        sessionId: _sessionId!,
        reviewedAt: now.millisecondsSinceEpoch,
        wasCorrect: isCorrect,
        grade: grade.name,
        responseMs: responseMs,
        wasNew: oldSnapshot.srsState == SrsState.fresh,
        reviewKind: 'scheduled',
        stateBefore: Value(oldSnapshot.srsState.name),
        stateAfter: Value(newSnapshot.srsState.name),
      ));
    });

    // Advance queue or repeat if failed/stepped
    List<Question> updatedQueue = List.from(state.queue);
    
    if (newSnapshot.srsState == SrsState.learning || newSnapshot.srsState == SrsState.relearning) {
      if (newSnapshot.dueAt != null && newSnapshot.dueAt! <= now.millisecondsSinceEpoch + 1440 * 60 * 1000) {
        // Just append to end if it's due same day
        updatedQueue.add(q);
      }
    }

    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= updatedQueue.length) {
      if (_sessionId != null) {
        await (db.update(db.sessions)..where((t) => t.id.equals(_sessionId!)))
            .write(SessionsCompanion(
          state: const Value('finished'),
          endedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ));
        
        // Evaluate session finish achievements
        final sessionRow = await (db.select(db.sessions)..where((t) => t.id.equals(_sessionId!))).getSingleOrNull();
        final sessionDate = DateTime.fromMillisecondsSinceEpoch(sessionRow?.startedAt ?? DateTime.now().millisecondsSinceEpoch);
        final isBefore0900 = sessionDate.hour < 9;
        
        // We need to count correct answers. We can query review_log for this session.
        final logs = await (db.select(db.reviewLog)..where((t) => t.sessionId.equals(_sessionId!))).get();
        final correctCount = logs.where((l) => l.wasCorrect).length;
        
        await achievementEngine.evaluateSessionFinish(
          logs.length, 
          correctCount, 
          isBefore0900
        );
      }
      state = state.copyWith(status: SessionStatus.finished, queue: updatedQueue, currentIndex: nextIndex);
    } else {
      state = state.copyWith(
        status: SessionStatus.answering, 
        queue: updatedQueue, 
        currentIndex: nextIndex,
        questionStartTime: DateTime.now(),
      );
    }
  }

  Future<void> abandon() async {
    if (_sessionId != null) {
      await (db.update(db.sessions)..where((t) => t.id.equals(_sessionId!)))
          .write(SessionsCompanion(
        state: const Value('abandoned'),
        endedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));
    }
    state = state.copyWith(status: SessionStatus.finished);
  }

  Future<void> toggleWeakFlag() async {
    if (state.status != SessionStatus.answering || state.queue.isEmpty) return;
    final item = state.queue[state.currentIndex];
    final rs = await (db.select(db.reviewStates)..where((t) => t.questionId.equals(item.id))).getSingleOrNull();
    if (rs != null) {
      await (db.update(db.reviewStates)..where((t) => t.questionId.equals(item.id))).write(
        ReviewStatesCompanion(isWeak: Value(!rs.isWeak)),
      );
    }
  }
}

class SessionArgs {
  final String mode;
  final int? limit;
  final int? packId;
  final int? topicId;
  final bool includeNew;

  const SessionArgs({
    this.mode = 'daily',
    this.limit,
    this.packId,
    this.topicId,
    this.includeNew = false,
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
          includeNew == other.includeNew;

  @override
  int get hashCode =>
      mode.hashCode ^
      limit.hashCode ^
      packId.hashCode ^
      topicId.hashCode ^
      includeNew.hashCode;
}

final sessionStateProvider = StateNotifierProvider.autoDispose.family<SessionStateNotifier, SessionState, SessionArgs>((ref, args) {
  final db = ref.watch(dbProvider);
  const config = SrsConfig();
  final queueBuilder = SessionQueueBuilder(db: db, config: config);
  final engine = QeSREngine(config: config);
  final gradeDeriver = GradeDeriver(config);
  final streakEngine = StreakEngine(db: db, config: config);

  return SessionStateNotifier(
    db: db,
    config: config,
    queueBuilder: queueBuilder,
    engine: engine,
    gradeDeriver: gradeDeriver,
    streakEngine: streakEngine,
    achievementEngine: ref.watch(achievementEngineProvider),
    args: args,
  );
});
