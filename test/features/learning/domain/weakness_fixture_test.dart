import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/weakness.dart';
import 'package:qe_edu/features/learning/domain/xp_engine.dart';

void main() {
  group('Weakness Precedence & Cure Rules (FR-C3 / §13.8)', () {
    const config = SrsConfig(); // weakCureStreak = 3, weakLapseThreshold = 3
    const detector = WeaknessDetector(config);

    bool evaluateNewWeak({
      required bool wasWeak,
      required bool isCorrect,
      required ReviewSnapshot newSnapshot,
      required List<bool> recentAccuracy,
    }) {
      final detectorWeak = detector.isWeak(
        currentState: newSnapshot,
        recentAccuracy: recentAccuracy,
      );

      if (isCorrect &&
          newSnapshot.consecutiveCorrect >= config.weakCureStreak) {
        return false;
      } else if (detectorWeak) {
        return true;
      } else {
        return wasWeak;
      }
    }

    test('lapse-weak question cured after 3 consecutive correct answers', () {
      // Question has 3 lapses -> detector.isWeak is true
      const snap1 = ReviewSnapshot(
        srsState: SrsState.relearning,
        lapses: 3,
        consecutiveCorrect: 1,
      );
      // Correct 1: consecutiveCorrect = 1 < 3 -> still weak
      final weak1 = evaluateNewWeak(
        wasWeak: true,
        isCorrect: true,
        newSnapshot: snap1,
        recentAccuracy: [true],
      );
      expect(weak1, isTrue);

      const snap2 = ReviewSnapshot(
        srsState: SrsState.relearning,
        lapses: 3,
        consecutiveCorrect: 2,
      );
      // Correct 2: consecutiveCorrect = 2 < 3 -> still weak
      final weak2 = evaluateNewWeak(
        wasWeak: true,
        isCorrect: true,
        newSnapshot: snap2,
        recentAccuracy: [true, true],
      );
      expect(weak2, isTrue);

      const snap3 = ReviewSnapshot(
        srsState: SrsState.review,
        lapses: 3,
        consecutiveCorrect: 3,
      );
      // Correct 3: consecutiveCorrect = 3 >= 3 -> cured!
      final weak3 = evaluateNewWeak(
        wasWeak: true,
        isCorrect: true,
        newSnapshot: snap3,
        recentAccuracy: [true, true, true],
      );
      expect(weak3, isFalse);

      final cured = true && !weak3 && true; // wasWeak && !newWeak && isCorrect
      expect(cured, isTrue);

      // Verify +5 XP cure bonus
      final xp = XpEngine.calculateAnswerXp(
        grade: Grade.good,
        wasNew: false,
        isWeak: true,
        isNowCorrect: true,
        isCuringWeakness: cured,
      );
      expect(xp, 15); // 10 base + 5 cure bonus
    });

    test('manual weak flag survives correct answer when detection is false', () {
      // Question has 0 lapses, 100% accuracy, but was manually flagged (wasWeak = true)
      const snap = ReviewSnapshot(
        srsState: SrsState.review,
        lapses: 0,
        consecutiveCorrect: 1,
      );

      final newWeak = evaluateNewWeak(
        wasWeak: true,
        isCorrect: true,
        newSnapshot: snap,
        recentAccuracy: [true],
      );

      // consecutiveCorrect = 1 < 3, detector.isWeak = false -> carry-over preserves manual flag!
      expect(newWeak, isTrue);
    });

    test('fresh lapse after cure re-triggers weak flag', () {
      // Question was cured (wasWeak = false), now answered wrong (Grade.again)
      const snap = ReviewSnapshot(
        srsState: SrsState.relearning,
        lapses: 3,
        consecutiveCorrect: 0,
      );

      final newWeak = evaluateNewWeak(
        wasWeak: false,
        isCorrect: false,
        newSnapshot: snap,
        recentAccuracy: [false],
      );

      // isCorrect = false, detectorWeak = true (lapses >= 3) -> re-trigger weak!
      expect(newWeak, isTrue);
    });
  });
}
