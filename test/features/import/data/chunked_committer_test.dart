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
    'commitBatchChunked commits questions and updates batch status to committed',
    () async {
      final batchId = await repository.createBatch(
        sourceType: 'csv',
        sourceName: 'test.csv',
        packUid: 'chunk-pack',
      );

      const pack = ParsedPack(
        metadata: ParsedMetadata(
          packId: 'chunk-pack',
          title: 'Chunk Pack',
          version: 1,
          language: 'en',
        ),
        questions: [
          ParsedQuestion(
            id: 'q1',
            type: 'mcq',
            question: 'Q1',
            options: ['A', 'B'],
            correctIndices: [0],
            topic: 'General',
            difficulty: 3,
            tags: [],
          ),
          ParsedQuestion(
            id: 'q2',
            type: 'mcq',
            question: 'Q2',
            options: ['C', 'D'],
            correctIndices: [1],
            topic: 'General',
            difficulty: 3,
            tags: [],
          ),
        ],
        findings: [],
      );

      await repository.stageParsedPack(batchId, pack);
      await repository.commitBatchChunked(batchId: batchId, pack: pack);

      final updatedBatch = await repository.getBatch(batchId);
      expect(updatedBatch!.state, equals('committed'));
      expect(updatedBatch.committedChunks, equals(2));

      final questions = await db.select(db.questions).get();
      expect(questions, hasLength(2));
    },
  );

  test('runJanitor cancels batches older than 24 hours', () async {
    final oldCutoff =
        DateTime.now().millisecondsSinceEpoch - (25 * 60 * 60 * 1000);

    final oldBatchId = await db
        .into(db.importBatches)
        .insert(
          ImportBatchesCompanion.insert(
            sourceType: 'csv',
            sourceName: 'old.csv',
            packUid: 'old-pack',
            state: 'staged',
            createdAt: oldCutoff,
          ),
        );

    final freshBatchId = await repository.createBatch(
      sourceType: 'csv',
      sourceName: 'fresh.csv',
      packUid: 'fresh-pack',
    );

    final cancelledCount = await repository.runJanitor();
    expect(cancelledCount, equals(1));

    final oldBatch = await repository.getBatch(oldBatchId);
    expect(oldBatch!.state, equals('cancelled'));

    final freshBatch = await repository.getBatch(freshBatchId);
    expect(freshBatch!.state, equals('staged'));
  });
}
