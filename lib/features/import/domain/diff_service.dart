import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/library/domain/question_text.dart';

class DiffResult {
  /// New questions, including ones a previous version had removed.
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

/// One staged row and what importing it does to the installed pack.
class StagedChange {
  final StagedQuestion row;
  final Map<String, dynamic> json;

  /// The installed question with the same id, active or not; null when new.
  final int? liveId;

  /// The installed question when the learner changed it, and the pack's version
  /// of what they changed.
  final ({Question mine, QuestionText original})? edited;

  /// `add` | `update` | `unchanged` | `skip`
  final String action;

  const StagedChange({
    required this.row,
    required this.json,
    required this.liveId,
    required this.action,
    this.edited,
  });

  String get questionUid => json['id'] as String? ?? '';
  String get topicName => json['topic'] as String? ?? '';
}

class DiffService {
  static const int _pageSize = 500;

  final QeDatabase _db;

  DiffService(this._db);

  /// Performs diff comparison between staged questions in [batchId] and live questions in [packUid].
  /// Updates [StagedQuestion.action] for each row and returns aggregated [DiffResult].
  Future<DiffResult> computeAndApplyDiff({
    required int batchId,
    required String packUid,
  }) => _db.transaction(() async {
    final pack = await (_db.select(
      _db.packs,
    )..where((p) => p.packUid.equals(packUid))).getSingleOrNull();
    return walk(batchId: batchId, packId: pack?.id);
  });

  /// Classifies the staged rows of [batchId] against the questions of [packId]
  /// (null when the pack isn't installed), records each row's action, and hands
  /// the rows to [onPage] in pages. Questions are matched by their pack id,
  /// which is stable across versions (docs/pack_format.md). Words the learner
  /// added by hand are not part of the comparison.
  Future<DiffResult> walk({
    required int batchId,
    required int? packId,
    Future<void> Function(List<StagedChange> page)? onPage,
  }) async {
    final live = <String, ({int id, bool isActive})>{};
    final topicNames = <int, String>{};
    if (packId != null) {
      final q = _db.questions;
      final rows =
          await (_db.selectOnly(q)
                ..addColumns([q.id, q.questionUid, q.isActive])
                ..where(
                  q.packId.equals(packId) &
                      q.questionUid.like('$ownUidPrefix%').not(),
                ))
              .get();
      for (final r in rows) {
        live[r.read(q.questionUid)!] = (
          id: r.read(q.id)!,
          isActive: r.read(q.isActive)!,
        );
      }
      for (final t in await (_db.select(
        _db.topics,
      )..where((t) => t.packId.equals(packId))).get()) {
        topicNames[t.id] = t.name;
      }
    }

    int adds = 0;
    int updates = 0;
    int unchanged = 0;
    int activeInFile = 0;
    int lastRowNo = 0;

    while (true) {
      final rows =
          await (_db.select(_db.stagedQuestions)
                ..where(
                  (s) =>
                      s.batchId.equals(batchId) &
                      s.rowNo.isBiggerThanValue(lastRowNo),
                )
                ..orderBy([(s) => OrderingTerm.asc(s.rowNo)])
                ..limit(_pageSize))
              .get();
      if (rows.isEmpty) break;
      lastRowNo = rows.last.rowNo;

      final jsons = [
        for (final r in rows)
          jsonDecode(r.canonicalJson) as Map<String, dynamic>,
      ];
      final matches = [for (final j in jsons) live[j['id']]];
      final liveIds = [for (final m in matches) ?m?.id];
      final liveRows = liveIds.isEmpty
          ? const <int, Question>{}
          : {
              for (final q in await (_db.select(
                _db.questions,
              )..where((q) => q.id.isIn(liveIds))).get())
                q.id: q,
            };

      final originals = liveIds.isEmpty
          ? const <int, QuestionText>{}
          : {
              for (final r in await (_db.select(
                _db.questionRevisions,
              )..where((r) => r.questionId.isIn(liveIds))).get())
                r.questionId: QuestionText.decode(r.contentJson),
            };

      final page = <StagedChange>[];
      for (var i = 0; i < rows.length; i++) {
        final match = matches[i];
        final original = originals[match?.id];
        if (match != null && match.isActive) activeInFile++;

        final String action;
        if (rows[i].action == 'skip') {
          action = 'skip';
        } else if (match == null) {
          action = 'add';
          adds++;
        } else if (!match.isActive) {
          // Known to the database, so its row is updated, but to the learner
          // it comes back into the pack.
          action = 'update';
          adds++;
        } else {
          // What the learner changed is no difference between two versions.
          final live = liveRows[match.id]!;
          final question = original?.applyTo(live) ?? live;
          if (_differs(rows[i], jsons[i], question, topicNames)) {
            action = 'update';
            updates++;
          } else {
            action = 'unchanged';
            unchanged++;
          }
        }
        page.add(
          StagedChange(
            row: rows[i],
            json: jsons[i],
            liveId: match?.id,
            action: action,
            edited: original == null
                ? null
                : (mine: liveRows[match!.id]!, original: original),
          ),
        );
      }

      await _db.batch((b) {
        for (final c in page) {
          if (c.action == c.row.action) continue;
          b.update(
            _db.stagedQuestions,
            StagedQuestionsCompanion(action: Value(c.action)),
            where: (s) => s.id.equals(c.row.id),
          );
        }
      });
      await onPage?.call(page);
    }

    return DiffResult(
      addCount: adds,
      updateCount: updates,
      removeCount: live.values.where((q) => q.isActive).length - activeInFile,
      unchangedCount: unchanged,
    );
  }

  /// The content hash ignores casing, spacing, the chapter and the reference
  /// fields, so an equal hash alone doesn't mean there is nothing to update.
  bool _differs(
    StagedQuestion staged,
    Map<String, dynamic> json,
    Question live,
    Map<int, String> topicNames,
  ) {
    if (staged.contentHash != live.contentHash) return true;

    bool changed(
      String key,
      Object? liveValue, [
      Object? Function(dynamic)? f,
    ]) =>
        json.containsKey(key) &&
        (f == null ? json[key] : f(json[key])) != liveValue;

    return changed('type', live.qtype) ||
        changed('question', live.stem) ||
        changed('options', live.optionsJson, jsonEncode) ||
        changed('correctIndices', live.correctJson, jsonEncode) ||
        changed('explanation', live.explanation) ||
        changed('topic', topicNames[live.topicId]) ||
        changed('subtopic', live.subtopic) ||
        changed('difficulty', live.difficulty) ||
        changed('tags', live.tags, (t) => (t as List).join(',')) ||
        changed('reference', live.reference) ||
        changed('mediaJson', live.mediaJson);
  }
}
