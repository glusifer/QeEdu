import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/import/domain/content_hash.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';

class ImportRepository {
  final QeDatabase _db;
  final Clock _clock;

  ImportRepository(this._db, this._clock);

  /// Checks if a pack exists by uid, returning its version string if found, or null.
  Future<int?> getExistingPackVersion(String packUid) async {
    final query = _db.select(_db.packs)
      ..where((t) => t.packUid.equals(packUid));
    final existing = await query.getSingleOrNull();
    return existing?.version;
  }

  /// Writes a fully parsed pack to the database in a single transaction.
  /// Progress callback is invoked between 500-question batches.
  Future<void> writeNewPack(
    ParsedPack pack, {
    void Function(int processed, int total)? onProgress,
  }) async {
    final meta = pack.metadata;
    if (meta == null) throw Exception('Cannot write pack without metadata');

    final nowMs = _clock.now().millisecondsSinceEpoch;

    await _db.transaction(() async {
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
                  : 1, // qe-csv/2 or 1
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

      // 3. Batch insert questions
      const int batchSize = 500;
      int processed = 0;

      while (processed < pack.questions.length) {
        final end = (processed + batchSize > pack.questions.length)
            ? pack.questions.length
            : processed + batchSize;
        final batch = pack.questions.sublist(processed, end);

        final companions = batch.map((q) {
          final tid = topicIdMap[q.topic]!;
          final hash = ContentHash.generate(q);

          return QuestionsCompanion.insert(
            packId: packId,
            topicId: tid,
            questionUid: q.id,
            contentHash: hash,
            qtype: q.type,
            stem: q.question,
            optionsJson: jsonEncode(q.options),
            correctJson: jsonEncode(q.correctIndices),
            explanation: Value(q.explanation),
            reference: Value(q.reference),
            subtopic: Value(q.subtopic),
            difficulty: Value(q.difficulty),
            tags: Value(q.tags.join(';')),
            mediaJson: Value(q.mediaJson),
          );
        }).toList();

        await _db.batch((b) {
          b.insertAll(
            _db.questions,
            companions,
            mode: InsertMode.insertOrIgnore,
          );
        });

        processed = end;
        if (onProgress != null) {
          onProgress(processed, pack.questions.length);
        }
      }

      await _db.learningDao.ensureReviewStatesExist();
    });
  }
}

final importRepositoryProvider = Provider<ImportRepository>((ref) {
  return ImportRepository(ref.watch(dbProvider), ref.watch(clockProvider));
});
