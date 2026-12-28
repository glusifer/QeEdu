import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/study_data_changes.dart';
import 'package:qe_edu/core/db/tables.dart' show SessionRowState;
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/gamification/domain/achievement_engine.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/gamification/domain/streak_engine.dart';
import 'package:qe_edu/features/learning/data/session_writer.dart';
import 'package:qe_edu/features/learning/domain/answer_processor.dart';
import 'package:qe_edu/features/learning/domain/choice_filler.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/learning_providers.dart';
import 'package:qe_edu/features/learning/domain/question_review_item.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/session_queue_builder.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';
import 'package:qe_edu/features/stats/data/session_history_repository.dart';
import 'package:qe_edu/features/stats/data/stats_repository.dart';

typedef _SavedAnswer = ({
  List<Question> queue,
  int answeredCount,
  int correctCount,
  int baseXp,
  List<QuestionReviewItem> responses,
});

enum SessionStatus { loading, answering, revealed, finished, abandoned }

/// Why the clock of a question stands still.
enum PauseReason { appHidden, media, speech }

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

  /// Answered questions that a pack update hid while the session waited.
  /// They stay at the front of the stored queue, so that its first
  /// `answeredCount` entries are always the answered ones.
  List<int> _hiddenAnswered = const [];

  Future<void> _init() async {
    if (args.resumeSessionId case final id?) {
      final row = await (db.select(
        db.sessions,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row != null && row.state == SessionRowState.active.name) {
        return _resume(row);
      }
      // Gone or ended meanwhile: start today's session instead.
    }

    final now = clock.now();
    final built = switch (args.mode) {
      'weak' => await queueBuilder.buildWeakQueue(
        args.limit ?? 20,
        packId: args.packId,
        topicId: args.topicId,
      ),
      'collection' => await queueBuilder.buildCollectionQueue(
        args.questionIds ?? const [],
      ),
      'custom' => await queueBuilder.buildCustomQueue(
        args.limit ?? 20,
        now,
        packId: args.packId,
        topicId: args.topicId,
        includeNew: args.includeNew,
      ),
      _ => await queueBuilder.buildDailyQueue(now),
    };
    if (built.isEmpty) {
      state = state.copyWith(status: SessionStatus.finished);
      return;
    }
    final queue = await ChoiceFiller(
      db,
    ).fill(built, seed: now.millisecondsSinceEpoch);

    _sessionId = await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            startedAt: now.millisecondsSinceEpoch,
            mode: args.mode,
            state: SessionRowState.active.name,
            queueJson: jsonEncode([for (final q in queue) q.id]),
            plannedCount: Value(queue.length),
            singleRun: Value(args.disableSrsRepeats),
          ),
        );
    state = SessionState(
      status: SessionStatus.answering,
      queue: queue,
      questionStartTime: now,
      streakAtStart: await _readCounter('streak_current'),
      xpTotalBefore: await db.learningDao.getLifetimeXp(),
      initialQueueLength: queue.length,
      isSingleRun: args.disableSrsRepeats,
    );
  }

  /// Goes on where [row] stopped, with everything its summary needs.
  Future<void> _resume(Session row) async {
    _sessionId = row.id;
    final ids = (jsonDecode(row.queueJson) as List).cast<int>();
    final stored = await (db.select(
      db.questions,
    )..where((t) => t.id.isIn(ids) & t.isActive.equals(true))).get();
    final active = {
      for (final q in await ChoiceFiller(db).fill(stored, seed: row.startedAt))
        q.id: q,
    };
    final answered = ids.take(row.answeredCount);
    _hiddenAnswered = [
      for (final id in answered)
        if (!active.containsKey(id)) id,
    ];
    final position = answered.length - _hiddenAnswered.length;

    final resumed = SessionState(
      status: SessionStatus.answering,
      queue: [for (final id in ids) ?active[id]],
      currentIndex: position,
      questionStartTime: clock.now(),
      answeredCount: row.answeredCount,
      correctCount: row.correctCount,
      streakAtStart: await _readCounter('streak_current'),
      xpTotalBefore: await db.learningDao.getLifetimeXp() - row.xpEarned,
      baseXpEarnedInSession: row.xpEarned,
      // Repeats have the id of their question.
      initialQueueLength: active.length,
      userResponses: await SessionHistoryRepository(
        db,
      ).getSessionReviewItems(row.id),
      isSingleRun: row.singleRun,
    );
    state = await _withDueSteps(resumed);

    if (position < state.queue.length) return;
    // The app closed between the last answer and "Next", or the remaining
    // questions are gone.
    if (row.answeredCount == 0) {
      await abandon();
      state = state.copyWith(status: SessionStatus.finished);
    } else {
      await _finish();
    }
  }

  /// A number kept in app_meta, such as the streak.
  Future<int> _readCounter(String key) async {
    final row = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return int.tryParse(row?.value ?? '') ?? 0;
  }

  // The answer saved at reveal, waiting for "Next" to move on.
  _SavedAnswer? _saved;
  Future<void>? _saving;
  bool _advancing = false;

  DateTime? _pausedAt;

  final Set<PauseReason> _pauses = {};

  /// What follows isn't thinking time, until [resumeTimer] with the same
  /// [reason].
  void pauseTimer([PauseReason reason = PauseReason.appHidden]) {
    _pauses.add(reason);
    _pausedAt ??= clock.now();
  }

  void resumeTimer([PauseReason reason = PauseReason.appHidden]) {
    _pauses.remove(reason);
    if (_pauses.isNotEmpty) return;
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
    // Answered while a video plays: the clock has been standing still.
    final now = _pausedAt ?? clock.now();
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
      // Kept until moving on worked, so trying again can't save it twice.
      final saved = _saved ??= await _writeAnswer(q);
      await _advance(saved);
      _saved = null;
      _saving = null;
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

    if (!state.isSingleRun) {
      if (outcome.next.srsState == SrsState.learning ||
          outcome.next.srsState == SrsState.relearning) {
        // A step without a delay comes back after a few cards. The others
        // wait until they are due (spec §13.6.2): see [_withDueSteps].
        if (outcome.next.dueAt != null &&
            outcome.next.dueAt! <= now.millisecondsSinceEpoch) {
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
              jsonEncode([
                ..._hiddenAnswered,
                for (final q in updatedQueue) q.id,
              ]),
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

  /// [session] with the cards at its end whose next step fell due since they
  /// were answered here, such as the 10-minute step (spec §13.10.5). Those
  /// still waiting when it ends are the first of the next session.
  Future<SessionState> _withDueSteps(SessionState session) async {
    if (session.isSingleRun) return session;
    final position = session.currentIndex;
    final ahead = {for (final q in session.queue.skip(position)) q.id};
    final answered = {
      for (final q in session.queue.take(position))
        if (!ahead.contains(q.id)) q.id: q,
    };
    final due =
        await (db.select(db.reviewStates)
              ..where(
                (t) =>
                    t.questionId.isIn(answered.keys) &
                    t.srsState.isIn([
                      SrsState.learning.name,
                      SrsState.relearning.name,
                    ]) &
                    t.isSuspended.equals(false) &
                    t.dueAt.isSmallerOrEqualValue(
                      clock.now().millisecondsSinceEpoch,
                    ),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
            .get();
    if (due.isEmpty) return session;
    return session.copyWith(
      queue: [
        ...session.queue,
        for (final row in due) answered[row.questionId]!,
      ],
    );
  }

  Future<void> _advance(_SavedAnswer saved) async {
    final nextIndex = state.currentIndex + 1;
    final next = await _withDueSteps(
      state.copyWith(
        queue: saved.queue,
        currentIndex: nextIndex,
        answeredCount: saved.answeredCount,
        correctCount: saved.correctCount,
        baseXpEarnedInSession: saved.baseXp,
        userResponses: saved.responses,
      ),
    );
    if (nextIndex >= next.queue.length) {
      await _finish(next);
    } else if (mounted) {
      // A video or a word of the question before may have been playing until
      // now.
      _pauses.removeAll([PauseReason.media, PauseReason.speech]);
      _pausedAt = _pauses.isEmpty ? null : clock.now();
      state = next.copyWith(
        status: SessionStatus.answering,
        questionStartTime: clock.now(),
      );
    }
  }

  /// Ends the session with every question answered: bonus XP, the session
  /// row, achievements. [last] is the state after the last answer.
  Future<void> _finish([SessionState? last]) async {
    final done = last ?? state;
    final id = _sessionId!;
    final now = clock.now();
    // Spec §13.11.3: the multiplier uses the streak at session start.
    final finalXp = XpEngine.calculateSessionXp(
      baseAnswerXpTotal: done.baseXpEarnedInSession,
      isQueueExhausted: true,
      isDailyGoalCrossedInSession: false,
      currentStreak: done.streakAtStart,
    );
    final bonus = finalXp - done.baseXpEarnedInSession;

    // One transaction, so that trying again after an error can't add the
    // bonus twice.
    await db.transaction(() async {
      if (bonus > 0) await db.learningDao.addBonusXp(bonus);
      await (db.update(db.sessions)..where((t) => t.id.equals(id))).write(
        SessionsCompanion(
          state: Value(SessionRowState.finished.name),
          endedAt: Value(now.millisecondsSinceEpoch),
          xpEarned: Value(finalXp),
        ),
      );
    });

    try {
      await _evaluateAchievements(id);
    } catch (e) {
      // The session is saved; the next one checks them again.
      debugPrint('Checking achievements failed: $e');
    }
    if (!mounted) return;
    state = done.copyWith(status: SessionStatus.finished, finalXp: finalXp);
  }

  Future<void> _evaluateAchievements(int sessionId) async {
    final row = await (db.select(
      db.sessions,
    )..where((t) => t.id.equals(sessionId))).getSingle();
    await achievementEngine.evaluateSessionFinish(
      row.answeredCount,
      row.correctCount,
      DateTime.fromMillisecondsSinceEpoch(row.startedAt).hour < 9,
    );

    final stats = StatsRepository(db, clock);
    await achievementEngine.evaluateVolumeMetrics(
      lifetimeReviews: await stats.getLifetimeReviews(),
      lifetimeXp: await stats.getLifetimeXp(),
      masteredCount: await stats.getMasteredCount(),
      weakCures: await _readCounter('weak_cures_total'),
    );
    await achievementEngine.evaluateMastery();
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
      final onScreen = ref.watch(sessionsOnScreenProvider);
      onScreen.value++;
      ref.onDispose(() => onScreen.value--);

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
