import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/import/domain/validation_finding.dart';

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

  test('createBatch inserts import_batches record in staged state', () async {
    final batchId = await repository.createBatch(
      sourceType: 'csv',
      sourceName: 'api_5700.csv',
      packUid: 'pack-5700',
    );

    final batch = await repository.getBatch(batchId);
    expect(batch, isNotNull);
    expect(batch!.id, equals(batchId));
    expect(batch.sourceType, equals('csv'));
    expect(batch.sourceName, equals('api_5700.csv'));
    expect(batch.packUid, equals('pack-5700'));
    expect(batch.state, equals('staged'));
  });

  test(
    'stageParsedPack stores staged_questions and row validation findings',
    () async {
      final batchId = await repository.createBatch(
        sourceType: 'csv',
        sourceName: 'sample.csv',
        packUid: 'sample-pack',
      );

      const pack = ParsedPack(
        metadata: ParsedMetadata(
          packId: 'sample-pack',
          title: 'Sample',
          version: 1,
          language: 'en',
        ),
        questions: [
          ParsedQuestion(
            id: 'q1',
            type: 'mcq',
            question: 'What is API 570?',
            options: ['Piping', 'Vessels', 'Tanks'],
            correctIndices: [0],
            topic: 'General',
            difficulty: 3,
            tags: [],
          ),
        ],
        findings: [
          ValidationFinding(
            code: FindingCode.w105,
            rowNumber: 1,
            columnName: 'explanation',
            offendingValue: '',
          ),
        ],
      );

      await repository.stageParsedPack(batchId, pack);

      final updatedBatch = await repository.getBatch(batchId);
      expect(updatedBatch!.state, equals('validated'));

      final stagedRows = await repository.getStagedQuestions(batchId);
      expect(stagedRows, hasLength(1));
      expect(stagedRows.first.rowNo, equals(1));
      expect(stagedRows.first.action, equals('add'));

      final findings = await repository.batchFindings(batchId);
      expect(findings, hasLength(1));
      expect(findings.first.code, equals(FindingCode.w105));
      expect(findings.first.rowNumber, equals(1));
    },
  );
}
