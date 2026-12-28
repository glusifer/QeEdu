// Derived from qeEdu_initial_plan.md §6.10, §13.6, §13.11.1 and the M19
// achievement catalog — change the plan first.
//
// This is the anti-regression pack mandated by plan milestone M43 (Phase 10).
// Every expectation below is transcribed from the plan's normative tables, NOT
// observed from current output. Two Critical findings (FR-C1 inverted grading
// thresholds, FR-C2 dropped SM-2 lapse penalty) were fixed once, silently
// regressed, and shipped again undetected because every existing test injected
// its own SrsConfig and never exercised the real defaults. If a change makes a
// test here fail, the change is wrong until the plan says otherwise — amend the
// plan (§22.6), then this file, then the code. Do not delete or relax these to
// make a build pass.
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';
import 'package:qe_edu/features/learning/domain/answer_processor.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

void main() {
  group('Invariants & Anti-Regression Pack (Phase 5.3)', () {
    test('(a) SrsConfig defaults table (from plan §1.3 / §6.10)', () {
      const config = SrsConfig();

      expect(config.learningStepsStandard, [0, 10, 1440]);
      expect(config.learningStepsGentle, [0, 1440]);
      expect(config.graduatingIntervalDays, 1);
      expect(config.easyGraduateIntervalDays, 4);
      expect(config.startEase, 2.50);
      expect(config.minEase, 1.30);
      expect(config.maxEase, 2.80);
      expect(config.easePenaltyAgain, -0.20);
      expect(config.easePenaltyHard, -0.15);
      expect(config.easeBonusEasy, 0.15);
      expect(config.hardIntervalFactor, 1.2);
      expect(config.easyBonus, 1.3);
      expect(config.lapseIntervalFactor, 0.5);
      expect(config.maxIntervalDays, 365);
      expect(config.hesitationThresholdMs, 25000);
      expect(config.fastThresholdMs, 6000);
      expect(config.dailyNewLimit, 15);
      expect(config.sessionSize, 20);
      expect(config.weakInjectionPct, 20);
      expect(config.weakLapseThreshold, 3);
      expect(config.weakAccuracyWindow, 5);
      expect(config.weakAccuracyThreshold, 0.60);
      expect(config.weakCureStreak, 3);
      expect(config.masteredMinIntervalDays, 30);
      expect(config.masteredMinConsecutive, 4);
      expect(config.sameSessionGapCards, 10);
      expect(config.fuzzPct, 0.05);
      expect(config.dailyGoalReviews, 20);
    });

    test('(b) Grading boundary matrix (6 s / 25 s edges)', () {
      const config = SrsConfig();
      const deriver = GradeDeriver(config);

      ReviewSnapshot mockState(int correct) => ReviewSnapshot(
        srsState: SrsState.review,
        intervalDays: 1,
        ease: 2.5,
        consecutiveCorrect: correct,
      );

      // Incorrect is ALWAYS again, regardless of time
      expect(
        deriver.deriveGrade(
          isCorrect: false,
          responseMs: 5000,
          beforeState: mockState(2),
        ),
        Grade.again,
      );

      // Hesitation (> 25000)
      expect(
        deriver.deriveGrade(
          isCorrect: true,
          responseMs: 25001,
          beforeState: mockState(2),
        ),
        Grade.hard,
      );

      // Fast (<= 6000) AND consecutive >= 2
      expect(
        deriver.deriveGrade(
          isCorrect: true,
          responseMs: 6000,
          beforeState: mockState(2),
        ),
        Grade.easy,
      );

      // Fast (<= 6000) BUT consecutive < 2
      expect(
        deriver.deriveGrade(
          isCorrect: true,
          responseMs: 6000,
          beforeState: mockState(1),
        ),
        Grade.good,
      );

      // Normal time (6000 < x <= 25000)
      expect(
        deriver.deriveGrade(
          isCorrect: true,
          responseMs: 15000,
          beforeState: mockState(2),
        ),
        Grade.good,
      );
    });

    test('(c) XP value table §13.11.1', () {
      // Again = 2 XP
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.again,
          wasNew: false,
          isWeak: false,
          isNowCorrect: false,
          isCuringWeakness: false,
        ),
        2,
      );

      // Good/Easy/Hard base = 10 XP
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: false,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        10,
      );
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.easy,
          wasNew: false,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        10,
      );
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.hard,
          wasNew: false,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        10,
      );

      // wasNew = +2
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: true,
          isWeak: false,
          isNowCorrect: true,
          isCuringWeakness: false,
        ),
        12,
      );

      // isCuringWeakness = +5
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: false,
          isWeak: true,
          isNowCorrect: true,
          isCuringWeakness: true,
        ),
        15,
      );

      // wasNew + isCuringWeakness = +7 (technically wasNew and isCuringWeakness are mutually exclusive in practice, but logic dictates additive)
      expect(
        XpEngine.calculateAnswerXp(
          grade: Grade.good,
          wasNew: true,
          isWeak: true,
          isNowCorrect: true,
          isCuringWeakness: true,
        ),
        17,
      );

      // Session boundaries
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: true,
          currentStreak: 5,
        ),
        150,
      ); // 100 + 20 + 30 = 150
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: true,
          currentStreak: 7,
        ),
        165,
      ); // 150 * 1.1 = 165
      expect(
        XpEngine.calculateSessionXp(
          baseAnswerXpTotal: 100,
          isQueueExhausted: true,
          isDailyGoalCrossedInSession: true,
          currentStreak: 30,
        ),
        180,
      ); // 150 * 1.2 = 180
    });

    test('(d) Achievement trigger map (from 2.3)', () {
      final codes = AchievementCatalog.all.map((a) => a.code).toSet();
      final expected = {
        'first_steps',
        'streak_7',
        'streak_30',
        'streak_100',
        'goal_50',
        'early_bird',
        'reviews_100',
        'reviews_1000',
        'reviews_10000',
        'perfect_20',
        'xp_10000',
        'mastered_50',
        'mastered_500',
        'comeback_25',
        'topic_master',
        'pack_complete',
        'first_import',
        'packs_5',
        'explorer',
      };

      expect(codes.containsAll(expected), isTrue);
      expect(expected.containsAll(codes), isTrue);
    });

    test('(e) Fast < Hesitation Invariant', () {
      const config = SrsConfig();
      expect(config.fastThresholdMs, lessThan(config.hesitationThresholdMs));
    });

    test('(f) Review-kind emission matrix (3.9, spec §13.13)', () {
      const config = SrsConfig();
      final processor = AnswerProcessor(
        config: config,
        gradeDeriver: const GradeDeriver(config),
        engine: const QeSREngine(config: config),
      );
      const question = Question(
        id: 1,
        packId: 1,
        topicId: 1,
        questionUid: 'q1',
        contentHash: 'hash',
        qtype: 'single',
        stem: 'stem',
        optionsJson: '[]',
        correctJson: '[]',
        difficulty: 1,
        explanation: '',
        isActive: true,
        mediaJson: '[]',
        reference: '',
        subtopic: '',
        tags: '',
      );
      final now = DateTime(2026, 1, 1, 12);
      String kind(SrsState state, {required int dueInDays}) => processor
          .processAnswer(
            question: question,
            oldSnapshot: ReviewSnapshot(
              srsState: state,
              dueAt: dueFrom(now, dueInDays),
            ),
            isCorrect: true,
            responseMs: 5000,
            recentAccuracy: const [],
            now: now,
            wasWeak: false,
          )
          .reviewKind;

      for (final state in [
        SrsState.fresh,
        SrsState.learning,
        SrsState.relearning,
      ]) {
        expect(kind(state, dueInDays: 0), 'learning');
        expect(kind(state, dueInDays: 1), 'learning');
      }
      expect(kind(SrsState.review, dueInDays: -3), 'scheduled');
      expect(kind(SrsState.review, dueInDays: 0), 'scheduled');
      expect(kind(SrsState.review, dueInDays: 1), 'extra');
    });
  });
}
