import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';

class DiffResult {
  final int addCount;
  final int updateCount;
  final int removeCount;
  final int unchangedCount;

  const DiffResult({
    this.addCount = 0,
    this.updateCount = 0,
    this.removeCount = 0,
    this.unchangedCount = 0,
  });
}

class DiffService {
  final QeDatabase _db;

  DiffService(this._db);

  /// Performs diff comparison between staged questions in [batchId] and live questions in [packUid].
  /// Updates [StagedQuestion.action] for each row and returns aggregated [DiffResult].
  Future<DiffResult> computeAndApplyDiff({
    required int batchId,
    required String packUid,
  }) async {
    final pack = await (_db.select(_db.packs)
          ..where((p) => p.packUid.equals(packUid)))
        .getSingleOrNull();

    final liveMap = <String, String>{}; // questionUid -> contentHash
    if (pack != null) {
      final liveQuestions = await (_db.select(_db.questions)
            ..where((q) => q.packId.equals(pack.id)))
          .get();
      for (final q in liveQuestions) {
        liveMap[q.questionUid] = q.contentHash;
      }
    }

    final stagedQuestions = await (_db.select(_db.stagedQuestions)
          ..where((sq) => sq.batchId.equals(batchId)))
        .get();

    int adds = 0;
    int updates = 0;
    int unchanged = 0;

    await _db.transaction(() async {
      for (final sq in stagedQuestions) {
        String action = 'add';
        // Parse canonical JSON to get questionUid
        final contentHash = sq.contentHash;
        final liveHash = liveMap[sq.canonicalJson.contains('"id":')
            ? _extractIdFromCanonicalJson(sq.canonicalJson)
            : ''];

        if (liveHash != null) {
          if (liveHash == contentHash) {
            action = 'unchanged';
            unchanged++;
          } else {
            action = 'update';
            updates++;
          }
        } else {
          action = 'add';
          adds++;
        }

        await (_db.update(_db.stagedQuestions)
              ..where((r) => r.id.equals(sq.id)))
            .write(StagedQuestionsCompanion(action: Value(action)));
      }
    });

    return DiffResult(
      addCount: adds,
      updateCount: updates,
      removeCount: 0,
      unchangedCount: unchanged,
    );
  }

  String _extractIdFromCanonicalJson(String jsonStr) {
    try {
      final idMatch = RegExp(r'"id"\s*:\s*"([^"]+)"').firstMatch(jsonStr);
      return idMatch?.group(1) ?? '';
    } catch (_) {
      return '';
    }
  }
}
