import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/import/domain/content_hash.dart';
import 'package:qe_edu/features/import/domain/diff_service.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/import/domain/validation_finding.dart';
import 'package:qe_edu/features/library/domain/question_text.dart';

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

  /// Counts what committing [batchId] would do to the installed pack.
  Future<DiffResult> previewUpdate(int batchId) async {
    final batch = await getBatch(batchId);
    if (batch == null) throw Exception('Batch $batchId not found');
    return DiffService(
      _db,
    ).computeAndApplyDiff(batchId: batchId, packUid: batch.packUid);
  }

  /// Commits a staged batch, marks it 'committed' and drops its staged rows,
  /// which are a second copy of the pack.
  ///
  /// An installed pack is updated in place, matched by pack id, chapter name
  /// and question id, so schedules, notes, stars and links stay attached
  /// (audit C-01). Questions the new version no longer has are deactivated, not
  /// deleted: their progress is there if a later version brings them back.
  /// What the learner changed in a question stays changed.
  ///
  /// Everything happens in one transaction: an import that is interrupted
  /// leaves the installed pack exactly as it was (audit O-04). [adoptMedia]
  /// runs in it, and moves the pack's pictures and videos in place.
  Future<void> commitBatchChunked({
    required int batchId,
    required ParsedPack pack,
    Future<void> Function()? adoptMedia,
    void Function(int processed, int total)? onProgress,
  }) async {
    final batch = await getBatch(batchId);
    if (batch == null) throw Exception('Batch $batchId not found');

    final meta = pack.metadata;
    if (meta == null) throw Exception('Cannot commit pack without metadata');

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final total = pack.questions.length;

    await _db.transaction(() async {
      await adoptMedia?.call();
      final existing = await (_db.select(
        _db.packs,
      )..where((p) => p.packUid.equals(meta.packId))).getSingleOrNull();

      final packId = await _writePack(existing, pack, meta, nowMs);
      final topicIds = await _writeTopics(packId, pack);

      int processed = 0;
      await DiffService(_db).walk(
        batchId: batchId,
        packId: existing?.id,
        onPage: (page) async {
          await _db.batch((b) {
            for (final change in page) {
              final liveId = change.liveId;
              if (change.action == 'add') {
                b.insert(
                  _db.questions,
                  _questionCompanion(change, packId, topicIds),
                );
              } else if (change.action == 'update') {
                final update = _questionCompanion(
                  change,
                  packId,
                  topicIds,
                ).copyWith(updatedAt: Value(nowMs));
                b.update(
                  _db.questions,
                  change.edited == null
                      ? update
                      : _keepEdits(b, change, update),
                  where: (q) => q.id.equals(liveId!),
                );
              }
            }
          });
          processed += page.length;
          onProgress?.call(processed, total);
        },
      );

      if (existing != null) await _deactivateMissing(packId, batchId, nowMs);

      await _db.learningDao.ensureReviewStatesExist();

      await _deleteStagedRows(batchId);
      await (_db.update(
        _db.importBatches,
      )..where((b) => b.id.equals(batchId))).write(
        ImportBatchesCompanion(
          state: const Value('committed'),
          committedChunks: Value(processed),
          totalsJson: Value(
            jsonEncode({
              if (batch.totalsJson != null)
                ...jsonDecode(batch.totalsJson!) as Map<String, dynamic>,
              'title': meta.title,
            }),
          ),
        ),
      );
    });
  }

  /// [update] with what the learner changed put back. The pack's new version
  /// becomes the one they can restore.
  QuestionsCompanion _keepEdits(
    Batch b,
    StagedChange change,
    QuestionsCompanion update,
  ) {
    final (:mine, :original) = change.edited!;
    final now = QuestionText(
      type: update.qtype.value,
      stem: update.stem.value,
      options: (jsonDecode(update.optionsJson.value) as List).cast<String>(),
      correct: (jsonDecode(update.correctJson.value) as List).cast<int>(),
      explanation: update.explanation.value,
      reference: update.reference.value,
    );
    final text = QuestionText.of(mine).rebase(before: original, now: now);
    if (text.sameAs(now)) {
      b.deleteWhere(_db.questionRevisions, (r) => r.questionId.equals(mine.id));
      return update;
    }
    b.update(
      _db.questionRevisions,
      QuestionRevisionsCompanion(contentJson: Value(now.encode())),
      where: (r) => r.questionId.equals(mine.id),
    );
    final kept = text.applyTo(mine);
    return update.copyWith(
      qtype: Value(kept.qtype),
      stem: Value(kept.stem),
      optionsJson: Value(kept.optionsJson),
      correctJson: Value(kept.correctJson),
      explanation: Value(kept.explanation),
      reference: Value(kept.reference),
      contentHash: Value(kept.contentHash),
    );
  }

  /// Inserts the pack, or updates [existing] and returns its id. The import
  /// date stays, because new cards are introduced in that order.
  Future<int> _writePack(
    Pack? existing,
    ParsedPack pack,
    ParsedMetadata meta,
    int nowMs,
  ) async {
    final companion = PacksCompanion.insert(
      packUid: meta.packId,
      title: meta.title,
      certification: Value(meta.certification),
      version: Value(meta.version),
      schemaVersion: pack.chapterIntros.isNotEmpty || meta.overview.isNotEmpty
          ? 2
          : 1,
      language: Value(meta.language),
      author: Value(meta.author),
      description: Value(meta.description),
      overview: Value(meta.overview),
      questionCount: pack.questions.length,
      importedAt: nowMs,
      updatedAt: nowMs,
    );
    if (existing == null) return _db.into(_db.packs).insert(companion);

    final renamed = await _wasRenamed(existing);
    final ownWords = await _db.questions
        .count(
          where: (q) =>
              q.packId.equals(existing.id) &
              q.questionUid.like('$ownUidPrefix%'),
        )
        .getSingle();
    await (_db.update(_db.packs)..where((p) => p.id.equals(existing.id))).write(
      companion.copyWith(
        importedAt: const Value.absent(),
        title: renamed ? const Value.absent() : null,
        questionCount: Value(pack.questions.length + ownWords),
      ),
    );
    return existing.id;
  }

  /// Whether the learner gave [pack] a title other than the one it was last
  /// imported with. Older batches only have that title in
  /// sourceName.
  Future<bool> _wasRenamed(Pack pack) async {
    final last = await _lastCommittedBatch(pack.packUid);
    if (last == null) return false;
    final totals = last.totalsJson == null
        ? const <String, dynamic>{}
        : jsonDecode(last.totalsJson!) as Map<String, dynamic>;
    return pack.title != (totals['title'] ?? last.sourceName);
  }

  /// Inserts new chapters and updates known ones in place, which keeps their
  /// "intro seen" mark. Returns chapter name -> topic id.
  Future<Map<String, int>> _writeTopics(int packId, ParsedPack pack) async {
    final known = {
      for (final t in await (_db.select(
        _db.topics,
      )..where((t) => t.packId.equals(packId))).get())
        t.name: t.id,
    };
    final ids = <String, int>{};
    for (final name in pack.questions.map((q) => q.topic).toSet()) {
      final intro = pack.chapterIntros[name];
      final companion = TopicsCompanion.insert(
        packId: packId,
        name: name,
        sortOrder: ids.length,
        summary: Value(intro?.summary ?? ''),
        keyPoints: Value(intro?.keyPoints ?? ''),
        whyEssential: Value(intro?.whyEssential ?? ''),
      );
      final knownId = known[name];
      if (knownId == null) {
        ids[name] = await _db.into(_db.topics).insert(companion);
      } else {
        await (_db.update(
          _db.topics,
        )..where((t) => t.id.equals(knownId))).write(companion);
        ids[name] = knownId;
      }
    }
    return ids;
  }

  QuestionsCompanion _questionCompanion(
    StagedChange change,
    int packId,
    Map<String, int> topicIds,
  ) {
    final json = change.json;
    return QuestionsCompanion.insert(
      packId: packId,
      topicId: topicIds[change.topicName] ?? topicIds.values.first,
      questionUid: change.questionUid,
      contentHash: change.row.contentHash,
      qtype: json['type'] as String? ?? 'mcq',
      stem: json['question'] as String? ?? '',
      optionsJson: jsonEncode(json['options'] ?? []),
      correctJson: jsonEncode(json['correctIndices'] ?? []),
      explanation: Value(json['explanation'] as String? ?? ''),
      subtopic: Value(json['subtopic'] as String? ?? ''),
      difficulty: Value(json['difficulty'] as int? ?? 3),
      tags: Value((json['tags'] as List?)?.join(',') ?? ''),
      reference: Value(json['reference'] as String? ?? ''),
      mediaJson: Value(json['mediaJson'] as String? ?? '[]'),
      isActive: const Value(true),
    );
  }

  /// Hides the questions of [packId] that batch [batchId] doesn't contain, and
  /// drops chapters nothing belongs to any more. The learner's own words stay.
  Future<void> _deactivateMissing(int packId, int batchId, int nowMs) async {
    await _db.customUpdate(
      '''
      UPDATE questions SET is_active = 0, updated_at = ?
      WHERE pack_id = ? AND is_active = 1
      AND question_uid NOT LIKE '$ownUidPrefix%' AND question_uid NOT IN (
        SELECT json_extract(canonical_json, '\$.id')
        FROM staged_questions WHERE batch_id = ?
      )
      ''',
      variables: [
        Variable.withInt(nowMs),
        Variable.withInt(packId),
        Variable.withInt(batchId),
      ],
      updates: {_db.questions},
      updateKind: UpdateKind.update,
    );
    await _db.customUpdate(
      '''
      DELETE FROM topics WHERE pack_id = ?
      AND id NOT IN (SELECT topic_id FROM questions WHERE pack_id = ?)
      ''',
      variables: [Variable.withInt(packId), Variable.withInt(packId)],
      updates: {_db.topics},
      updateKind: UpdateKind.delete,
    );
  }

  Future<ImportBatch?> _lastCommittedBatch(String packUid) =>
      (_db.select(_db.importBatches)
            ..where(
              (b) => b.packUid.equals(packUid) & b.state.equals('committed'),
            )
            ..orderBy([
              (b) => OrderingTerm.desc(b.createdAt),
              (b) => OrderingTerm.desc(b.id),
            ])
            ..limit(1))
          .getSingleOrNull();

  Future<void> _deleteStagedRows(int batchId) => (_db.delete(
    _db.stagedQuestions,
  )..where((q) => q.batchId.equals(batchId))).go();

  /// Forgets a batch the learner decided not to import.
  Future<void> discardBatch(int batchId) => _db.transaction(() async {
    await _deleteStagedRows(batchId);
    await (_db.update(_db.importBatches)..where((b) => b.id.equals(batchId)))
        .write(const ImportBatchesCompanion(state: Value('cancelled')));
  });

  /// Cancels batches older than 24 hours that never got committed, as when the
  /// app was closed during an import, and drops their staged rows.
  Future<int> runJanitor() => _db.transaction(() async {
    final cutoff =
        DateTime.now().millisecondsSinceEpoch - (24 * 60 * 60 * 1000);
    final cancelled =
        await (_db.update(_db.importBatches)..where(
              (b) =>
                  b.state.isIn(['staged', 'validated']) &
                  b.createdAt.isSmallerThanValue(cutoff),
            ))
            .write(const ImportBatchesCompanion(state: Value('cancelled')));
    await (_db.delete(_db.stagedQuestions)..where(
          (q) => q.batchId.isInQuery(
            _db.selectOnly(_db.importBatches)
              ..addColumns([_db.importBatches.id])
              ..where(_db.importBatches.state.equals('cancelled')),
          ),
        ))
        .go();
    return cancelled;
  });
}
