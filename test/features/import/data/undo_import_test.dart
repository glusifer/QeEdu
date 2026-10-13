import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';

void main() {
  late QeDatabase db;
  late StagingRepository repository;

  setUp(() {
    db = QeDatabase.forTesting(NativeDatabase.memory());
    repository = StagingRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'undoLastImport reverts added questions and marks batch cancelled',
    () async {
      final batchId = await repository.createBatch(
        sourceType: 'csv',
        sourceName: 'undo.csv',
        packUid: 'undo-pack',
      );

      const pack = ParsedPack(
        metadata: ParsedMetadata(
          packId: 'undo-pack',
          title: 'Undo Pack',
          version: 1,
          language: 'en',
        ),
        questions: [
          ParsedQuestion(
            id: 'q1',
            type: 'mcq',
            question: 'Question 1',
            options: ['A', 'B'],
            correctIndices: [0],
            topic: 'Topic 1',
            difficulty: 3,
            tags: [],
          ),
        ],
        findings: [],
      );

      await repository.stageParsedPack(batchId, pack);
      await repository.commitBatchChunked(batchId: batchId, pack: pack);

      expect(await repository.canUndoImport('undo-pack'), isTrue);

      final questionsBefore = await db.select(db.questions).get();
      expect(questionsBefore, hasLength(1));

      await repository.undoLastImport('undo-pack');

      final questionsAfter = await db.select(db.questions).get();
      expect(questionsAfter, isEmpty);

      final batchAfter = await repository.getBatch(batchId);
      expect(batchAfter!.state, equals('cancelled'));
      expect(await repository.canUndoImport('undo-pack'), isFalse);
    },
  );
}
