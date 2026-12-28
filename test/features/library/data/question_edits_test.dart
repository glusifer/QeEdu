import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/diff_service.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/library/data/question_edits_repository.dart';
import 'package:qe_edu/features/library/domain/question_text.dart';

import '../../../support/study_db.dart';

const _v1 = ParsedQuestion(
  id: 'q1',
  type: 'single',
  question: 'cat',
  options: ['кот', 'пёс', 'дом'],
  correctIndices: [1],
  explanation: 'an animal',
  topic: 'Animals',
  difficulty: 3,
  tags: [],
  reference: 'p. 1',
);

ParsedQuestion _changed({
  String question = 'cat',
  List<int> correct = const [1],
  String explanation = 'an animal',
  String topic = 'Animals',
}) => ParsedQuestion(
  id: _v1.id,
  type: _v1.type,
  question: question,
  options: _v1.options,
  correctIndices: correct,
  explanation: explanation,
  topic: topic,
  difficulty: 3,
  tags: const [],
  reference: _v1.reference,
);

ParsedPack _pack(List<ParsedQuestion> questions, int version) => ParsedPack(
  metadata: ParsedMetadata(
    packId: 'words',
    title: 'Words',
    version: version,
    language: 'en',
  ),
  questions: questions,
  findings: const [],
);

void main() {
  late QeDatabase db;
  late QuestionEditsRepository edits;

  setUp(() async {
    db = memoryDb();
    edits = QuestionEditsRepository(db, const SystemClock());
    await ImportRepository(
      db,
      const SystemClock(),
    ).writeNewPack(_pack([_v1], 1));
  });
  tearDown(() => db.close());

  Future<Question> question() => db.select(db.questions).getSingle();
  Future<QuestionText?> original() async =>
      edits.watchOriginal((await question()).id).first;

  /// Imports a version with [questions]; returns what the preview promised.
  Future<DiffResult> update(List<ParsedQuestion> questions) async {
    final pack = _pack(questions, 2);
    final staging = StagingRepository(db);
    final batch = await staging.createBatch(
      sourceType: 'csv',
      sourceName: 'words',
      packUid: 'words',
    );
    await staging.stageParsedPack(batch, pack);
    final preview = await staging.previewUpdate(batch);
    await staging.commitBatchChunked(batchId: batch, pack: pack);
    return preview;
  }

  Future<void> edit({
    String? stem,
    List<int>? correct,
    String? explanation,
  }) async {
    final q = await question();
    final text = QuestionText.of(q);
    await edits.save(
      q.id,
      QuestionText(
        type: text.type,
        stem: stem ?? text.stem,
        options: text.options,
        correct: correct ?? text.correct,
        explanation: explanation ?? text.explanation,
        reference: text.reference,
      ),
    );
  }

  test('a change can be taken back, by hand or with restore', () async {
    final before = await question();
    await edit(stem: 'the cat');
    expect((await question()).stem, 'the cat');
    expect((await question()).id, before.id);
    expect((await original())!.stem, 'cat');

    await edit(stem: 'a cat');
    expect((await original())!.stem, 'cat', reason: 'the pack’s, not the last');
    await edits.restore(before.id);
    expect((await question()).copyWith(updatedAt: const Value(null)), before);
    expect(await original(), isNull);

    await edit(stem: 'the cat');
    await edit(stem: 'cat');
    expect(await original(), isNull);
  });

  test('the same pack again changes nothing', () async {
    await edit(stem: 'the cat');
    final before = await question();
    final preview = await update([_v1]);
    expect((preview.updateCount, preview.unchangedCount), (0, 1));
    expect(await question(), before);
    expect((await original())!.stem, 'cat');
  });

  test('an update keeps the change, and restore brings its version', () async {
    await edit(stem: 'the cat');
    final preview = await update([_changed(question: 'CAT!')]);
    expect(preview.updateCount, 1);
    expect((await question()).stem, 'the cat');

    await edits.restore((await question()).id);
    expect((await question()).stem, 'CAT!');
  });

  test('parts the learner left alone follow the pack', () async {
    await edit(stem: 'the cat');
    await update([
      _changed(correct: [0], explanation: 'a small animal', topic: 'Pets'),
    ]);
    final q = await question();
    expect(q.stem, 'the cat');
    expect(q.correctJson, '[0]', reason: 'the pack fixed its answer');
    expect(q.explanation, 'a small animal');
    expect((await db.select(db.topics).getSingle()).name, 'Pets');
    expect((await original())!.correct, [0]);
  });

  test('a changed answer stays changed', () async {
    await edit(correct: [0]);
    await update([_changed(question: 'the cat')]);
    final q = await question();
    expect((q.correctJson, q.stem), ('[0]', 'the cat'));
    expect((await original())!.correct, [1]);
  });

  test('a fix the pack makes too is no change any more', () async {
    await edit(correct: [0]);
    await update([
      _changed(correct: [0]),
    ]);
    expect((await question()).correctJson, '[0]');
    expect(await original(), isNull);
  });

  test('a changed question that comes back is still changed', () async {
    const other = ParsedQuestion(
      id: 'q2',
      type: 'single',
      question: 'dog',
      options: ['a', 'b'],
      correctIndices: [0],
      topic: 'Animals',
      difficulty: 3,
      tags: [],
    );
    await edit(stem: 'the cat');
    final id = (await question()).id;
    Future<Question> cat() =>
        (db.select(db.questions)..where((q) => q.id.equals(id))).getSingle();
    await update([other]);
    expect((await cat()).isActive, isFalse);
    await update([_v1, other]);
    expect((await cat()).isActive, isTrue);
    expect((await cat()).stem, 'the cat');
  });
}
