import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/learning/domain/choice_filler.dart';
import 'package:qe_edu/features/learning/domain/option_order.dart';
import 'package:qe_edu/features/library/data/own_words_repository.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';

import '../../../support/study_db.dart';

typedef _Card = ({String id, String word, String answer, String topic});

ParsedPack _pack(List<_Card> cards, {int version = 1}) => ParsedPack(
  metadata: ParsedMetadata(
    packId: 'words',
    title: 'Words',
    version: version,
    language: 'en',
  ),
  questions: [
    for (final c in cards)
      ParsedQuestion(
        id: c.id,
        type: 'single',
        question: c.word,
        options: ['wrong', c.answer],
        correctIndices: const [1],
        topic: c.topic,
        difficulty: 3,
        tags: const [],
      ),
  ],
  findings: const [],
);

_Card _card(String word, String answer, {String topic = 'Home'}) =>
    (id: word, word: word, answer: answer, topic: topic);

void main() {
  late Directory root;
  late QeDatabase db;
  late ImportRepository packs;
  late OwnWordsRepository words;
  const clock = SystemClock();

  setUp(() {
    root = Directory.systemTemp.createTempSync('own_words_test');
    db = memoryDb();
    packs = ImportRepository(db, clock);
    final store = MediaStore(
      root: root,
      safetyCopies: Directory('${root.path}/s'),
    );
    words = OwnWordsRepository(db, clock, OwnMediaRepository(db, store), store);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<Topic> chapter(String name) =>
      (db.select(db.topics)..where((t) => t.name.equals(name))).getSingle();
  Future<Pack> pack() => db.select(db.packs).getSingle();

  Future<Question> add(
    String word,
    String answer, {
    String topic = 'Home',
    List<String> wrong = const [],
  }) async {
    final id = await words.add(
      (await pack()).id,
      OwnWord(
        topicId: (await chapter(topic)).id,
        word: word,
        answer: answer,
        wrongAnswers: wrong,
      ),
    );
    return (await words.find(id))!;
  }

  Future<List<String>> choices(Question q, {int seed = 1}) async {
    final filled = await ChoiceFiller(db).fill([q], seed: seed);
    return (jsonDecode(filled.single.optionsJson) as List).cast<String>();
  }

  test('a pack update leaves an added word alone', () async {
    await packs.writeNewPack(
      _pack([_card('cup', 'чашка'), _card('fork', 'вилка', topic: 'Kitchen')]),
    );
    final own = await add('spoon', 'ложка', topic: 'Kitchen');
    expect((await pack()).questionCount, 3);
    await (db.update(db.reviewStates)
          ..where((r) => r.questionId.equals(own.id)))
        .write(const ReviewStatesCompanion(intervalDays: Value(45)));

    // The new version even drops the word's chapter.
    final update = _pack([_card('cup', 'чашка')], version: 2);
    final staging = StagingRepository(db);
    final batch = await staging.createBatch(
      sourceType: 'csv',
      sourceName: 'words',
      packUid: 'words',
    );
    await staging.stageParsedPack(batch, update);
    final preview = await staging.previewUpdate(batch);
    expect(preview.removeCount, 1, reason: 'only the fork');
    await staging.commitBatchChunked(batchId: batch, pack: update);

    final after = (await words.find(own.id))!;
    expect(after, own);
    expect(after.isActive, isTrue);
    expect((await chapter('Kitchen')).id, own.topicId);
    expect((await pack()).questionCount, 2);
    final state = await (db.select(
      db.reviewStates,
    )..where((r) => r.questionId.equals(own.id))).getSingle();
    expect(state.intervalDays, 45);
  });

  test('a word can be learned at once, before the rest of the pack', () async {
    await packs.writeNewPack(
      _pack([for (var i = 0; i < 20; i++) _card('w$i', 'a$i')]),
    );
    final own = await add('spoon', 'ложка');
    expect((await db.learningDao.getNewCards(5)).first, own);
    final practice = await db.learningDao.getCustomPracticeCards(
      5,
      dueBeforeMs: 0,
      includeNew: true,
    );
    expect(practice.first, own);
  });

  group('missing wrong answers', () {
    test('come from the chapter first, and are not stored', () async {
      await packs.writeNewPack(
        _pack([
          for (final a in ['чашка', 'вилка', 'нож']) _card('w $a', a),
          for (final a in ['поезд', 'пальто', 'мост'])
            _card('w $a', a, topic: 'City'),
        ]),
      );
      final own = await add('spoon', 'ложка');
      final options = await choices(own);
      expect(options.first, 'ложка');
      expect(options.skip(1), unorderedEquals(['чашка', 'вилка', 'нож']));
      expect((await words.find(own.id))!.optionsJson, '["ложка"]');
    });

    test('fill up what the learner typed, from the whole pack', () async {
      await packs.writeNewPack(
        _pack([_card('cup', 'чашка'), _card('train', 'поезд', topic: 'City')]),
      );
      final own = await add('spoon', 'ложка', wrong: ['ложа']);
      expect(await choices(own), ['ложка', 'ложа', 'чашка', 'поезд']);
    });

    test('are never right, doubled or "all of the above"', () async {
      await packs.writeNewPack(
        _pack([
          _card('a', 'Ложка'),
          _card('b', 'чашка'),
          _card('c', 'Чашка '),
          _card('Spoon', 'ложечка'),
          _card('d', 'All of the above'),
        ]),
      );
      final own = await add('spoon', 'ложка');
      final options = await choices(own);
      expect(options, hasLength(2));
      expect(options.last.trim().toLowerCase(), 'чашка');
    });

    test('are as long as the right one where possible', () async {
      await packs.writeNewPack(
        _pack([
          for (var i = 0; i < 9; i++)
            _card('a$i', 'a whole sentence about number $i of the chapter'),
          for (final a in ['поезд', 'пальто', 'мост'])
            _card('w $a', a, topic: 'City'),
        ]),
      );
      final options = await choices(await add('spoon', 'ложка'));
      expect(options.skip(1), unorderedEquals(['поезд', 'пальто', 'мост']));
    });

    test('differ between sessions, not within one', () async {
      await packs.writeNewPack(
        _pack([for (var i = 0; i < 30; i++) _card('w$i', 'answer$i')]),
      );
      final own = await add('spoon', 'ложка');
      expect(await choices(own, seed: 7), await choices(own, seed: 7));
      final all = {
        for (var seed = 0; seed < 5; seed++)
          (await choices(own, seed: seed)).join(),
      };
      expect(all.length, greaterThan(1));
    });

    test('can be impossible to find, which the page asks about', () async {
      await packs.writeNewPack(_pack([_card('cup', 'ложка')]));
      final packId = (await pack()).id;
      final topicId = (await chapter('Home')).id;
      final word = OwnWord(topicId: topicId, word: 'spoon', answer: 'Ложка');
      expect(await words.hasWrongChoice(packId, word), isFalse);
      expect(
        await words.hasWrongChoice(
          packId,
          OwnWord(topicId: topicId, word: 'spoon', answer: 'Нож'),
        ),
        isTrue,
      );
    });
  });

  test('the right answer never keeps its first place', () {
    final places = {
      for (var position = 0; position < 20; position++)
        optionOrder(
          options: ['True', 'False', 'Maybe'],
          qtype: 'single',
          questionUid: '${ownUidPrefix}1',
          sessionId: 1,
          position: position,
        ).indexOf(0),
    };
    expect(places, {0, 1, 2});
  });

  test('a changed word keeps its schedule, a deleted one is gone', () async {
    await packs.writeNewPack(_pack([_card('cup', 'чашка')]));
    final own = await add('spon', 'ложка');
    await words.update(
      own,
      OwnWord(
        topicId: own.topicId,
        word: 'spoon',
        answer: 'ложка',
        wrongAnswers: const ['нож'],
        explanation: 'cutlery',
        reference: 'p. 5',
      ),
    );
    final changed = (await words.find(own.id))!;
    final read = OwnWord.of(changed);
    expect(read.word, 'spoon');
    expect(read.answer, 'ложка');
    expect(read.wrongAnswers, ['нож']);
    expect(read.explanation, 'cutlery');
    expect(read.reference, 'p. 5');
    expect(changed.questionUid, own.questionUid);

    await words.delete(changed);
    expect(await words.find(own.id), isNull);
    expect(await db.select(db.reviewStates).get(), hasLength(1));
    expect((await pack()).questionCount, 1);
  });

  test('a picture that cannot be used adds nothing', () async {
    await packs.writeNewPack(_pack([_card('cup', 'чашка')]));
    final bad = File('${root.path}/note.txt')..writeAsStringSync('no picture');
    final word = OwnWord(
      topicId: (await chapter('Home')).id,
      word: 'spoon',
      answer: 'ложка',
    );
    final packId = (await pack()).id;
    await expectLater(
      words.add(packId, word, media: [bad]),
      throwsA(isA<MediaException>()),
    );
    expect(await db.select(db.questions).get(), hasLength(1));
    expect((await pack()).questionCount, 1);

    final id = await words.add(
      packId,
      word,
      media: [File('test/fixtures/media/crack.png')],
    );
    expect((await db.select(db.attachments).getSingle()).questionId, id);
  });
}
