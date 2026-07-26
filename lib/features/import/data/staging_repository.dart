import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/domain/content_hash.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/import/domain/validation_finding.dart';

final stagingRepositoryProvider = Provider<StagingRepository>((ref) {
  return StagingRepository(ref.watch(dbProvider));
});

class StagingRepository {
  final QeDatabase _db;

  StagingRepository(this._db);

  /// Creates a new import batch record and returns its auto-increment ID.
  Future<int> createBatch({
    required String sourceType,
    required String sourceName,
    required String packUid,
  }) async {
    final batchId = await _db.into(_db.importBatches).insert(
          ImportBatchesCompanion.insert(
            sourceType: sourceType,
            sourceName: sourceName,
            packUid: packUid,
            state: 'staged',
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    return batchId;
  }

  /// Writes parsed pack contents and validation findings into persistent staging tables.
  Future<void> stageParsedPack(int batchId, ParsedPack pack) async {
    final questions = pack.questions;
    final rowFindingsMap = <int, List<ValidationFinding>>{};

    for (final finding in pack.findings) {
      if (finding.rowNumber != null) {
        rowFindingsMap.putIfAbsent(finding.rowNumber!, () => []).add(finding);
      }
    }

    await _db.transaction(() async {
      int rowNo = 1;
      const int batchChunkSize = 500;
      int index = 0;

      while (index < questions.length) {
        final chunk = questions.sublist(
          index,
          index + batchChunkSize > questions.length
              ? questions.length
              : index + batchChunkSize,
        );

        final companions = chunk.map((q) {
          final currentRow = rowNo++;
          final findings = rowFindingsMap[currentRow] ?? [];
          final canonicalMap = {
            'id': q.id,
            'type': q.type,
            'question': q.question,
            'options': q.options,
            'correctIndices': q.correctIndices,
            'explanation': q.explanation,
            'topic': q.topic,
            'subtopic': q.subtopic,
            'difficulty': q.difficulty,
            'tags': q.tags,
            'reference': q.reference,
            'mediaJson': q.mediaJson,
          };

          final validationList = findings
              .map((f) => {
                    'code': f.code.code,
                    'severity': f.code.severity.name,
                    'message': f.code.message,
                    'rowNumber': f.rowNumber,
                    'columnName': f.columnName,
                    'offendingValue': f.offendingValue,
                  })
              .toList();

          return StagedQuestionsCompanion.insert(
            batchId: batchId,
            rowNo: currentRow,
            canonicalJson: jsonEncode(canonicalMap),
            contentHash: ContentHash.generate(q),
            validationJson: jsonEncode(validationList),
            action: 'add',
          );
        }).toList();

        await _db.batch((b) {
          b.insertAll(_db.stagedQuestions, companions);
        });

        index += chunk.length;
      }

      final errorCount = pack.findings
          .where((f) => f.code.severity == FindingSeverity.error)
          .length;
      final warningCount = pack.findings
          .where((f) => f.code.severity == FindingSeverity.warning)
          .length;

      final totals = {
        'total': questions.length,
        'errors': errorCount,
        'warnings': warningCount,
      };

      await (_db.update(_db.importBatches)
            ..where((b) => b.id.equals(batchId)))
          .write(
        ImportBatchesCompanion(
          state: const Value('validated'),
          totalsJson: Value(jsonEncode(totals)),
        ),
      );
    });
  }

  /// Returns a stream of the target import batch.
  Stream<ImportBatch?> watchBatch(int batchId) {
    return (_db.select(_db.importBatches)..where((b) => b.id.equals(batchId)))
        .watchSingleOrNull();
  }

  /// Returns the current import batch record.
  Future<ImportBatch?> getBatch(int batchId) async {
    return (_db.select(_db.importBatches)..where((b) => b.id.equals(batchId)))
        .getSingleOrNull();
  }

  /// Returns all staged question rows for the given batch.
  Future<List<StagedQuestion>> getStagedQuestions(int batchId) async {
    return (_db.select(_db.stagedQuestions)
          ..where((sq) => sq.batchId.equals(batchId))
          ..orderBy([(sq) => OrderingTerm.asc(sq.rowNo)]))
        .get();
  }

  /// Returns all parsed validation findings for a batch.
  Future<List<ValidationFinding>> batchFindings(int batchId) async {
    final rows = await getStagedQuestions(batchId);
    final results = <ValidationFinding>[];

    for (final row in rows) {
      if (row.validationJson.isNotEmpty && row.validationJson != '[]') {
        final list = jsonDecode(row.validationJson) as List;
        for (final item in list) {
          final map = item as Map<String, dynamic>;
          final codeStr = map['code'] as String?;
          final code = FindingCode.values.firstWhere(
            (c) => c.code == codeStr,
            orElse: () => FindingCode.w003,
          );
          results.add(
            ValidationFinding(
              code: code,
              rowNumber: map['rowNumber'] as int?,
              columnName: map['columnName'] as String?,
              offendingValue: map['offendingValue'] as String?,
            ),
          );
        }
      }
    }

    return results;
  }
}
