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
    final batchId = await _db
        .into(_db.importBatches)
        .insert(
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
              .map(
                (f) => {
                  'code': f.code.code,
                  'severity': f.code.severity.name,
                  'message': f.code.message,
                  'rowNumber': f.rowNumber,
                  'columnName': f.columnName,
                  'offendingValue': f.offendingValue,
                },
              )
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

      await (_db.update(
        _db.importBatches,
      )..where((b) => b.id.equals(batchId))).write(
        ImportBatchesCompanion(
          state: const Value('validated'),
          totalsJson: Value(jsonEncode(totals)),
        ),
      );
    });
  }

  /// Returns a stream of the target import batch.
  Stream<ImportBatch?> watchBatch(int batchId) {
    return (_db.select(
      _db.importBatches,
    )..where((b) => b.id.equals(batchId))).watchSingleOrNull();
  }

  /// Returns the current import batch record.
  Future<ImportBatch?> getBatch(int batchId) async {
    return (_db.select(
      _db.importBatches,
    )..where((b) => b.id.equals(batchId))).getSingleOrNull();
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

  /// Commits a staged batch in chunks of 500 questions per transaction.
  /// Updates batch.committedChunks after each chunk and marks batch 'committed' when complete.
  Future<void> commitBatchChunked({
    required int batchId,
    required ParsedPack pack,
    void Function(int processed, int total)? onProgress,
  }) async {
    final batch = await getBatch(batchId);
    if (batch == null) throw Exception('Batch $batchId not found');

    final meta = pack.metadata;
    if (meta == null) throw Exception('Cannot commit pack without metadata');

    final nowMs = DateTime.now().millisecondsSinceEpoch;

    // Set batch state to committing
    await (_db.update(_db.importBatches)..where((b) => b.id.equals(batchId)))
        .write(const ImportBatchesCompanion(state: Value('committing')));

    // 1. Upsert Pack
    final packId = await _db
        .into(_db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: meta.packId,
            title: meta.title,
            certification: Value(meta.certification),
            version: Value(meta.version),
            schemaVersion:
                pack.chapterIntros.isNotEmpty || meta.overview.isNotEmpty
                ? 2
                : 1,
            language: Value(meta.language),
            author: Value(meta.author),
            description: Value(meta.description),
            overview: Value(meta.overview),
            questionCount: pack.questions.length,
            importedAt: nowMs,
            updatedAt: nowMs,
          ),
          mode: InsertMode.insertOrReplace,
        );

    // 2. Discover and Upsert Topics
    final topicNames = pack.questions.map((q) => q.topic).toSet();
    final topicIdMap = <String, int>{};
    int sortOrder = 0;
    for (final topicName in topicNames) {
      final intro = pack.chapterIntros[topicName];
      final tid = await _db
          .into(_db.topics)
          .insert(
            TopicsCompanion.insert(
              packId: packId,
              name: topicName,
              sortOrder: sortOrder++,
              summary: intro != null
                  ? Value(intro.summary)
                  : const Value.absent(),
              keyPoints: intro != null
                  ? Value(intro.keyPoints)
                  : const Value.absent(),
              whyEssential: intro != null
                  ? Value(intro.whyEssential)
                  : const Value.absent(),
            ),
            mode: InsertMode.insertOrReplace,
          );
      topicIdMap[topicName] = tid;
    }

    final stagedRows = await getStagedQuestions(batchId);
    int startIndex = batch.committedChunks;
    const int chunkSize = 500;

    while (startIndex < stagedRows.length) {
      final endIndex = (startIndex + chunkSize > stagedRows.length)
          ? stagedRows.length
          : startIndex + chunkSize;

      final chunk = stagedRows.sublist(startIndex, endIndex);

      await _db.transaction(() async {
        for (final row in chunk) {
          if (row.action == 'skip') continue;

          final jsonMap = jsonDecode(row.canonicalJson) as Map<String, dynamic>;
          final topicName = jsonMap['topic'] as String? ?? '';
          final tid = topicIdMap[topicName] ?? topicIdMap.values.first;

          final qId = await _db
              .into(_db.questions)
              .insert(
                QuestionsCompanion.insert(
                  packId: packId,
                  topicId: tid,
                  questionUid: jsonMap['id'] as String? ?? '',
                  contentHash: row.contentHash,
                  qtype: jsonMap['type'] as String? ?? 'mcq',
                  stem: jsonMap['question'] as String? ?? '',
                  optionsJson: jsonEncode(jsonMap['options'] ?? []),
                  correctJson: jsonEncode(jsonMap['correctIndices'] ?? []),
                  explanation: Value(jsonMap['explanation'] as String? ?? ''),
                  subtopic: Value(jsonMap['subtopic'] as String? ?? ''),
                  difficulty: Value(jsonMap['difficulty'] as int? ?? 3),
                  tags: Value((jsonMap['tags'] as List?)?.join(',') ?? ''),
                  reference: Value(jsonMap['reference'] as String? ?? ''),
                  mediaJson: Value(jsonMap['mediaJson'] as String? ?? '[]'),
                ),
                mode: InsertMode.insertOrReplace,
              );

          // Ensure review_state exists for question
          await _db
              .into(_db.reviewStates)
              .insert(
                ReviewStatesCompanion.insert(
                  questionId: Value(qId),
                  srsState: 'fresh',
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }

        await (_db.update(_db.importBatches)
              ..where((b) => b.id.equals(batchId)))
            .write(ImportBatchesCompanion(committedChunks: Value(endIndex)));
      });

      onProgress?.call(endIndex, stagedRows.length);
      startIndex = endIndex;
    }

    // Mark completed
    await (_db.update(_db.importBatches)..where((b) => b.id.equals(batchId)))
        .write(const ImportBatchesCompanion(state: Value('committed')));
  }

  /// Cancels any staged/validated batches older than 24 hours.
  Future<int> runJanitor() async {
    final cutoff =
        DateTime.now().millisecondsSinceEpoch - (24 * 60 * 60 * 1000);
    return (_db.update(_db.importBatches)..where(
          (b) =>
              b.state.isIn(['staged', 'validated']) &
              b.createdAt.isSmallerThanValue(cutoff),
        ))
        .write(const ImportBatchesCompanion(state: Value('cancelled')));
  }

  /// Checks if the pack has a recent committed import batch that can be undone.
  Future<bool> canUndoImport(String packUid) async {
    final batch =
        await (_db.select(_db.importBatches)
              ..where(
                (b) => b.packUid.equals(packUid) & b.state.equals('committed'),
              )
              ..orderBy([(b) => OrderingTerm.desc(b.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return batch != null;
  }

  /// Undoes the last committed import batch for a pack, reverting added questions.
  Future<void> undoLastImport(String packUid) async {
    final batch =
        await (_db.select(_db.importBatches)
              ..where(
                (b) => b.packUid.equals(packUid) & b.state.equals('committed'),
              )
              ..orderBy([(b) => OrderingTerm.desc(b.createdAt)])
              ..limit(1))
            .getSingleOrNull();

    if (batch == null) return;

    final stagedRows = await getStagedQuestions(batch.id);

    final pack = await (_db.select(
      _db.packs,
    )..where((p) => p.packUid.equals(packUid))).getSingleOrNull();

    if (pack == null) return;

    await _db.transaction(() async {
      for (final sq in stagedRows) {
        if (sq.action == 'add') {
          final jsonMap = jsonDecode(sq.canonicalJson) as Map<String, dynamic>;
          final qUid = jsonMap['id'] as String? ?? '';
          await (_db.delete(_db.questions)..where(
                (q) => q.packId.equals(pack.id) & q.questionUid.equals(qUid),
              ))
              .go();
        }
      }

      await (_db.update(_db.importBatches)..where((b) => b.id.equals(batch.id)))
          .write(const ImportBatchesCompanion(state: Value('cancelled')));
    });
  }
}
