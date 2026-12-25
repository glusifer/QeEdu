import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/tables.dart' show SessionRowState;
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/data/session_writer.dart';
import 'package:qe_edu/features/learning/domain/answer_processor.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/learning_providers.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

typedef _SavedAnswer = ({
  List<Question> queue,
  int answeredCount,
  int correctCount,
  int baseXp,
  List<QuestionReviewItem> responses,
});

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

  /// Render → answer-commit time of the current question, captured at
  /// reveal (spec §13.4.2) so explanation reading time isn't counted.
  final int? responseMs;

  /// True while the current answer is being written; the UI disables "Next".
  final bool isSaving;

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
    this.responseMs,
    this.isSaving = false,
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
    int? responseMs,
    bool? isSaving,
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
      responseMs: responseMs ?? this.responseMs,
      isSaving: isSaving ?? this.isSaving,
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
  int? get sessionId => _sessionId;

  Future<void> _init() async {
    List<Question> queue = [];
    int initialAnsweredCount = 0;
    int initialCorrectCount = 0;
    int initialQueueLength = 0;

    if (args.resumeSessionId != null) {
      final sessionRow = await (db.select(
        db.sessions,
      )..where((t) => t.id.equals(args.resumeSessionId!))).getSingleOrNull();
      if (sessionRow != null &&
          sessionRow.state == SessionRowState.active.name) {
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
            )..where((t) => t.id.isIn(qids) & t.isActive.equals(true))).get();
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
        queue = await queueBuilder.buildWeakQueue(
          args.limit ?? 20,
          packId: args.packId,
          topicId: args.topicId,
        );
      } else if (args.mode == 'collection') {
        queue = await queueBuilder.buildCollectionQueue(
          args.questionIds ?? const [],
        );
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
              state: SessionRowState.active.name,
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

  // The answer saved at reveal, waiting for "Next" to move on.
  _SavedAnswer? _saved;
  Future<void>? _saving;
  bool _advancing = false;

  DateTime? _pausedAt;

  /// The app left the screen: that time isn't thinking time.
  void pauseTimer() => _pausedAt ??= clock.now();

  void resumeTimer() {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    final startedAt = state.questionStartTime;
    if (pausedAt == null || startedAt == null) return;
    state = state.copyWith(
      questionStartTime: startedAt.add(clock.now().difference(pausedAt)),
    );
  }

  /// Shows the result and saves the answer at once: revealing is the commit
  /// moment (spec §13.4.2/§13.4.3), so closing the session before "Next"
  /// can't discard an answer the user has already seen.
  Future<void> reveal(bool isCorrect, {List<int>? selectedIndices}) {
    if (state.status != SessionStatus.answering) return Future.value();
    final q = state.currentQuestion;
    if (q == null) return Future.value();
    final now = clock.now();
    state = state.copyWith(
      status: SessionStatus.revealed,
      isCurrentlyCorrect: isCorrect,
      lastSelectedIndices: selectedIndices,
      responseMs: now.difference(state.questionStartTime ?? now).inMilliseconds,
      isSaving: true,
    );
    return _saving = _saveRevealed(q);
  }

  Future<void> _saveRevealed(Question q) async {
    try {
      _saved = await _writeAnswer(q);
    } catch (e) {
      // Retried by answer(), which surfaces the error if it persists.
      debugPrint('Saving the answer failed: $e');
    } finally {
      if (mounted) state = state.copyWith(isSaving: false);
    }
  }

  Future<void> answer() async {
    // Guarded synchronously, before the first await, so a second tap on
    // "Next" can't move on twice.
    if (state.status != SessionStatus.revealed || _advancing) return;
    final q = state.currentQuestion;
    if (q == null) return;
    _advancing = true;
    state = state.copyWith(isSaving: true);
    try {
      await _saving;
      final saved = _saved ?? await _writeAnswer(q);
      _saved = null;
      _saving = null;
      await _advance(saved);
    } finally {
      _advancing = false;
      if (mounted) state = state.copyWith(isSaving: false);
    }
  }

  Future<_SavedAnswer> _writeAnswer(Question q) async {
    final isCorrect = state.isCurrentlyCorrect ?? false;
    final now = clock.now();
    final responseMs =
        state.responseMs ??
        now.difference(state.questionStartTime ?? now).inMilliseconds;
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

    final processor = AnswerProcessor(
      config: config,
      gradeDeriver: gradeDeriver,
      engine: engine,
    );

    final wasWeak = oldStateRow?.isWeak ?? false;

    final outcome = processor.processAnswer(
      question: q,
      oldSnapshot: oldSnapshot,
      isCorrect: isCorrect,
      responseMs: responseMs,
      recentAccuracy: recentAccuracy,
      now: now,
      wasWeak: wasWeak,
    );

    // Advance queue or repeat if failed/stepped
    final List<Question> updatedQueue = List.from(state.queue);

    if (!args.disableSrsRepeats) {
      if (outcome.next.srsState == SrsState.learning ||
          outcome.next.srsState == SrsState.relearning) {
        // Steps due today come back in this session; the one-day step waits
        // for tomorrow (spec §13.6.2).
        if (outcome.next.dueAt != null &&
            outcome.next.dueAt! < dueFrom(now, 1)) {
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

    final newAnsweredCount = state.answeredCount + 1;
    final newCorrectCount = state.correctCount + (isCorrect ? 1 : 0);
    var newBaseXp = state.baseXpEarnedInSession + outcome.answerXp;

    // The answer and the session row (resume position) commit together
    // (spec §13.10.6), so a crash can't leave them out of step.
    final writer = SessionWriter(db: db, streakEngine: streakEngine);
    await writer.writeAnswerOutcome(
      question: q,
      oldSnapshot: oldSnapshot,
      oldStateRow: oldStateRow,
      outcome: outcome,
      isCorrect: isCorrect,
      responseMs: responseMs,
      now: now,
      sessionId: _sessionId!,
      wasWeak: wasWeak,
      inSameTransaction: (goalNewlyMet) async {
        if (goalNewlyMet) newBaseXp += 30;
        await (db.update(
          db.sessions,
        )..where((t) => t.id.equals(_sessionId!))).write(
          SessionsCompanion(
            queueJson: Value(
              jsonEncode(updatedQueue.map((q) => q.id).toList()),
            ),
            answeredCount: Value(newAnsweredCount),
            correctCount: Value(newCorrectCount),
            xpEarned: Value(newBaseXp),
          ),
        );
      },
    );

    return (
      queue: updatedQueue,
      answeredCount: newAnsweredCount,
      correctCount: newCorrectCount,
      baseXp: newBaseXp,
      responses: updatedResponses,
    );
  }

  Future<void> _advance(_SavedAnswer saved) async {
    final now = clock.now();
    final updatedQueue = saved.queue;
    final nextIndex = state.currentIndex + 1;
    final newAnsweredCount = saved.answeredCount;
    final newCorrectCount = saved.correctCount;
    final newBaseXp = saved.baseXp;
    final updatedResponses = saved.responses;

    if (nextIndex >= updatedQueue.length) {
      int finalSessionXp = newBaseXp;

      if (_sessionId != null) {
        // Spec §13.11.3: the multiplier uses the streak at session start.
        finalSessionXp = XpEngine.calculateSessionXp(
          baseAnswerXpTotal: newBaseXp,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: false,
          currentStreak: state.streakAtStart,
        );

        final keyForDate = dateKey(now);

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
            state: Value(SessionRowState.finished.name),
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
        final xpTotalRow = await (db.select(
          db.appMeta,
        )..where((t) => t.key.equals('xp_total'))).getSingleOrNull();
        final lifetimeXp = int.tryParse(xpTotalRow?.value ?? '0') ?? 0;

        await achievementEngine.evaluateVolumeMetrics(
          lifetimeReviews: lifetimeReviews,
          lifetimeXp: lifetimeXp,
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
    await _saving;
    if (_sessionId != null) {
      await (db.update(
        db.sessions,
      )..where((t) => t.id.equals(_sessionId!))).write(
        SessionsCompanion(
          state: Value(SessionRowState.abandoned.name),
          endedAt: Value(clock.now().millisecondsSinceEpoch),
        ),
      );
    }
    state = state.copyWith(status: SessionStatus.abandoned);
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
  final List<int>? questionIds;

  const SessionArgs({
    this.mode = 'daily',
    this.limit,
    this.packId,
    this.topicId,
    this.includeNew = false,
    this.disableSrsRepeats = false,
    this.resumeSessionId,
    this.questionIds,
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
          resumeSessionId == other.resumeSessionId &&
          _sameIds(questionIds, other.questionIds);

  static bool _sameIds(List<int>? a, List<int>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      mode.hashCode ^
      limit.hashCode ^
      packId.hashCode ^
      topicId.hashCode ^
      includeNew.hashCode ^
      disableSrsRepeats.hashCode ^
      resumeSessionId.hashCode ^
      Object.hashAll(questionIds ?? const []);
}

final sessionStateProvider = StateNotifierProvider.autoDispose
    .family<SessionStateNotifier, SessionState, SessionArgs>((ref, args) {
      final db = ref.watch(dbProvider);
      // Read, not watched: a session keeps the settings it started with. A
      // change would rebuild it and lose the learner's place.
      final config = ref.read(srsConfigProvider);
      final queueBuilder = SessionQueueBuilder(db: db, config: config);
      final engine = QeSREngine(
        config: config,
        useGentleSteps: ref.read(gentleStepsProvider),
      );
      final gradeDeriver = GradeDeriver(config);
      final streakEngine = ref.read(streakEngineProvider);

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
