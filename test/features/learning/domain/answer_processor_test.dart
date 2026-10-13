import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/domain/answer_processor.dart';
import 'package:qe_edu/features/learning/domain/grade.dart';
import 'package:qe_edu/features/learning/domain/grade_deriver.dart';
import 'package:qe_edu/features/learning/domain/review_snapshot.dart';
import 'package:qe_edu/features/learning/domain/srs_config.dart';
import 'package:qe_edu/features/learning/domain/srs_engine.dart';

void main() {
  test('AnswerProcessor emits learning reviewKind for fresh card', () {
    const config = SrsConfig();
    const gradeDeriver = GradeDeriver(config);
    const engine = QeSREngine(config: config);
    final processor = AnswerProcessor(
      config: config,
      gradeDeriver: gradeDeriver,
      engine: engine,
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

    final outcome = processor.processAnswer(
      question: question,
      oldSnapshot: const ReviewSnapshot(srsState: SrsState.fresh),
      isCorrect: true,
      responseMs: 5000,
      recentAccuracy: [],
      now: DateTime(2026, 1, 1),
      wasWeak: false,
      argsMode: 'daily',
    );

    expect(outcome.reviewKind, equals('learning'));
    expect(outcome.grade, equals(Grade.good)); // Or easy depending on config
  });

  test(
    'AnswerProcessor emits scheduled reviewKind for due card in daily mode',
    () {
      const config = SrsConfig();
      const gradeDeriver = GradeDeriver(config);
      const engine = QeSREngine(config: config);
      final processor = AnswerProcessor(
        config: config,
        gradeDeriver: gradeDeriver,
        engine: engine,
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

      final now = DateTime(2026, 1, 1);
      final past = now.subtract(const Duration(days: 1));

      final outcome = processor.processAnswer(
        question: question,
        oldSnapshot: ReviewSnapshot(
          srsState: SrsState.review,
          dueAt: past.millisecondsSinceEpoch,
        ),
        isCorrect: true,
        responseMs: 5000,
        recentAccuracy: [],
        now: now,
        wasWeak: false,
        argsMode: 'daily',
      );

      expect(outcome.reviewKind, equals('scheduled'));
    },
  );
}
