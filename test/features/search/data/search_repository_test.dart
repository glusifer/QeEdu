import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/search/data/search_repository.dart';

void main() {
  late QeDatabase db;
  late SearchRepository repo;

  setUp(() async {
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    repo = SearchRepository(db);

    // Run migration
    await db.customSelect('SELECT 1').get();

    // Insert dummy data
    await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p1',
            title: 'Test Pack',
            schemaVersion: 1,
            questionCount: 2,
            importedAt: 0,
            updatedAt: 0,
          ),
        );
    await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(packId: 1, name: 'Test Topic', sortOrder: 1),
        );

    // Wait for triggers to fire, drift does it synchronously within the transaction.
  });

  tearDown(() async {
    await db.close();
  });

  test('what the user types is text, never query syntax (C-10)', () async {
    expect(repo.toFtsQuery('WPS* welding(1)'), '"WPS*"* AND "welding(1)"*');
    expect(repo.toFtsQuery('  *  '), '');
    expect(repo.toFtsQuery('5" pipe'), '"5"""* AND "pipe"*');

    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: 1,
            topicId: 1,
            questionUid: 'q1',
            contentHash: 'hash1',
            qtype: 'single',
            stem:
                'API-510 and B31.3 allow a 9.5% margin on a 1/2 inch weld, '
                "but what's NOT allowed? Überdruck",
            optionsJson: '[]',
            correctJson: '[]',
          ),
        );
    for (final typed in [
      'API-510',
      'B31.3',
      '9.5%',
      '1/2',
      "what's",
      'weld,',
      'NOT',
      'allow AND',
      '"weld"',
      'überdr',
    ]) {
      expect(await repo.search(typed), hasLength(1), reason: typed);
    }
    expect(await repo.search('API-570'), isEmpty);
  });

  test('trigger sync tests: insert, update, delete', () async {
    // Insert
    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: 1,
            topicId: 1,
            questionUid: 'q1',
            contentHash: 'hash1',
            qtype: 'single',
            stem: 'What is WPS?',
            optionsJson: '["A", "B"]',
            correctJson: '[0]',
          ),
        );

    var res = await repo.search('WPS');
    expect(res.length, 1);
    expect(res.first.question.stem, 'What is WPS?');
    expect(res.first.snippetStem, contains('<b>WPS</b>'));

    // Update
    await db
        .update(db.questions)
        .replace(
          const Question(
            id: 1,
            packId: 1,
            topicId: 1,
            questionUid: 'q1',
            contentHash: 'hash1',
            qtype: 'single',
            stem: 'What is PQR?', // changed stem
            optionsJson: '["A", "B"]',
            correctJson: '[0]',
            explanation: '',
            reference: '',
            subtopic: '',
            difficulty: 3,
            tags: '',
            mediaJson: '[]',
            isActive: true,
          ),
        );

    res = await repo.search('WPS');
    expect(res.length, 0); // shouldn't find WPS anymore

    res = await repo.search('PQR');
    expect(res.length, 1); // should find PQR

    // Delete
    await db
        .delete(db.questions)
        .delete(
          const Question(
            id: 1,
            packId: 1,
            topicId: 1,
            questionUid: 'q1',
            contentHash: 'hash1',
            qtype: 'single',
            stem: 'What is PQR?',
            optionsJson: '["A", "B"]',
            correctJson: '[0]',
            explanation: '',
            reference: '',
            subtopic: '',
            difficulty: 3,
            tags: '',
            mediaJson: '[]',
            isActive: true,
          ),
        );

    res = await repo.search('PQR');
    expect(res.length, 0); // shouldn't find anything
  });

  test('relevance smoke fixture: WPS ranks stem-hit above tag-hit', () async {
    // stem hit
    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: 1,
            topicId: 1,
            questionUid: 'q1',
            contentHash: 'hash1',
            qtype: 'single',
            stem: 'Define WPS in welding',
            optionsJson: '[]',
            correctJson: '[]',
          ),
        );
    // tag hit
    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            packId: 1,
            topicId: 1,
            questionUid: 'q2',
            contentHash: 'hash2',
            qtype: 'single',
            stem: 'Other topic',
            optionsJson: '[]',
            correctJson: '[]',
            tags: const Value('WPS'),
          ),
        );

    final res = await repo.search('WPS');
    expect(res.length, 2);
    // bm25 assigns lower (more negative) score for better matches.
    // Stem is earlier in columns, might have different weight, but FTS5 bm25 default might rank stem hit better because it's a longer text?
    // Let's just assert the stem hit is first
    expect(res[0].question.id, 1); // stem hit
    expect(res[1].question.id, 2); // tag hit
  });
}
