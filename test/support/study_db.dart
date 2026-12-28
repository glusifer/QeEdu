import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// An in-memory database for tests that need real study data.
QeDatabase memoryDb() => QeDatabase.forTesting(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Adds a pack with one chapter per entry of [chapters], each holding that
/// many questions. Question ids continue from the last one in the database,
/// the stem is `Q<id>`, and every question starts with [state] (fresh by
/// default). Returns the pack id.
Future<int> seedPack(
  QeDatabase db, {
  String uid = 'p',
  Map<String, int> chapters = const {'T': 1},
  ReviewStatesCompanion state = const ReviewStatesCompanion(
    srsState: Value('fresh'),
  ),
}) => db.transaction(() async {
  final packId = await db
      .into(db.packs)
      .insert(
        PacksCompanion.insert(
          packUid: uid,
          title: uid,
          schemaVersion: 1,
          questionCount: chapters.values.fold(0, (a, b) => a + b),
          importedAt: 0,
          updatedAt: 0,
        ),
      );
  var sortOrder = 0;
  for (final MapEntry(key: name, value: count) in chapters.entries) {
    final topicId = await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(
            packId: packId,
            name: name,
            sortOrder: sortOrder++,
          ),
        );
    for (var i = 0; i < count; i++) {
      final id = await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              packId: packId,
              topicId: topicId,
              questionUid: '$uid-$name-$i',
              contentHash: '$uid-$name-$i',
              qtype: 'single',
              stem: '',
              optionsJson: jsonEncode(['A', 'B']),
              correctJson: jsonEncode([0]),
            ),
          );
      await (db.update(db.questions)..where((q) => q.id.equals(id))).write(
        QuestionsCompanion(stem: Value('Q$id')),
      );
      await db
          .into(db.reviewStates)
          .insert(state.copyWith(questionId: Value(id)));
    }
  }
  return packId;
});

/// Changes the review state of one question.
Future<void> setReviewState(
  QeDatabase db,
  int questionId,
  ReviewStatesCompanion state,
) => (db.update(
  db.reviewStates,
)..where((r) => r.questionId.equals(questionId))).write(state);

/// Adds one answer to the review log.
Future<void> logAnswer(
  QeDatabase db,
  int questionId,
  DateTime at, {
  bool correct = true,
  bool wasNew = false,
  String kind = 'scheduled',
  String stateBefore = 'review',
  String stateAfter = 'review',
  (int, int)? interval,
}) => db
    .into(db.reviewLog)
    .insert(
      ReviewLogCompanion.insert(
        questionId: questionId,
        sessionId: 0,
        reviewedAt: at.millisecondsSinceEpoch,
        wasCorrect: correct,
        grade: correct ? 'good' : 'again',
        responseMs: 1000,
        wasNew: wasNew,
        reviewKind: kind,
        stateBefore: Value(stateBefore),
        stateAfter: Value(stateAfter),
        intervalBefore: Value(interval?.$1),
        intervalAfter: Value(interval?.$2),
      ),
    );

/// A question in review that is marked weak and isn't due.
const weakReview = ReviewStatesCompanion(
  srsState: Value('review'),
  intervalDays: Value(5),
  isWeak: Value(true),
  lastReviewedAt: Value(0),
  dueAt: Value(8640000000000000),
);
