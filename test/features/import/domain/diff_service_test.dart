import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/domain/diff_service.dart';

void main() {
  late QeDatabase db;
  late DiffService diffService;

  setUp(() {
    db = QeDatabase.forTesting(NativeDatabase.memory());
    diffService = DiffService(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'computeAndApplyDiff classifies rows as add when pack does not exist',
    () async {
      final batchId = await db
          .into(db.importBatches)
          .insert(
            ImportBatchesCompanion.insert(
              sourceType: 'csv',
              sourceName: 'test.csv',
              packUid: 'pack-new',
              state: 'staged',
              createdAt: 1700000000000,
            ),
          );

      await db
          .into(db.stagedQuestions)
          .insert(
            StagedQuestionsCompanion.insert(
              batchId: batchId,
              rowNo: 1,
              canonicalJson: '{"id":"q1","stem":"Stem 1"}',
              contentHash: 'hash1',
              validationJson: '[]',
              action: 'add',
            ),
          );

      final diff = await diffService.computeAndApplyDiff(
        batchId: batchId,
        packUid: 'pack-new',
      );

      expect(diff.addCount, equals(1));
      expect(diff.updateCount, equals(0));
      expect(diff.unchangedCount, equals(0));
    },
  );

  test('computeAndApplyDiff identifies unchanged and updated rows', () async {
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'pack-existing',
            title: 'Existing',
            schemaVersion: 1,
            questionCount: 2,
            importedAt: 0,
            updatedAt: 0,
          ),
        );

    final topicId = await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(packId: packId, name: 'General', sortOrder: 1),
        );

    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: packId,
            topicId: topicId,
            questionUid: 'q1',
            contentHash: 'same-hash',
            qtype: 'mcq',
            stem: 'Same',
            optionsJson: '[]',
            correctJson: '[]',
          ),
        );

    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: packId,
            topicId: topicId,
            questionUid: 'q2',
            contentHash: 'old-hash',
            qtype: 'mcq',
            stem: 'Old Stem',
            optionsJson: '[]',
            correctJson: '[]',
          ),
        );

    final batchId = await db
        .into(db.importBatches)
        .insert(
          ImportBatchesCompanion.insert(
            sourceType: 'csv',
            sourceName: 'test.csv',
            packUid: 'pack-existing',
            state: 'staged',
            createdAt: 1700000000000,
          ),
        );

    await db
        .into(db.stagedQuestions)
        .insert(
          StagedQuestionsCompanion.insert(
            batchId: batchId,
            rowNo: 1,
            canonicalJson: '{"id":"q1","stem":"Same"}',
            contentHash: 'same-hash',
            validationJson: '[]',
            action: 'add',
          ),
        );

    await db
        .into(db.stagedQuestions)
        .insert(
          StagedQuestionsCompanion.insert(
            batchId: batchId,
            rowNo: 2,
            canonicalJson: '{"id":"q2","stem":"New Stem"}',
            contentHash: 'new-hash',
            validationJson: '[]',
            action: 'add',
          ),
        );

    final diff = await diffService.computeAndApplyDiff(
      batchId: batchId,
      packUid: 'pack-existing',
    );

    expect(diff.unchangedCount, equals(1));
    expect(diff.updateCount, equals(1));
    expect(diff.addCount, equals(0));
  });
}
