import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';

class SearchResult {
  final Question question;
  final String? snippetStem;
  final String? snippetOptions;
  final String? snippetExplanation;

  SearchResult({
    required this.question,
    this.snippetStem,
    this.snippetOptions,
    this.snippetExplanation,
  });
}

class SearchRepository {
  final QeDatabase _db;

  SearchRepository(this._db);

  String sanitizeQuery(String input) {
    // Strip FTS operators: " * ( ) :
    final sanitized = input.replaceAll(RegExp(r'["*():]'), ' ');
    final terms = sanitized
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (terms.isEmpty) return '';
    return terms.map((t) => '$t*').join(' AND ');
  }

  Future<List<SearchResult>> search(
    String query, {
    int limit = 50,
    int offset = 0,
    int? packId,
  }) async {
    final sanitized = sanitizeQuery(query);
    if (sanitized.isEmpty) return [];

    final q = sanitized.replaceAll("'", "''"); // escape single quotes for SQL

    // Snippet indexes matching FTS columns:
    // stem=0, options_text=1, explanation=2, tags=3
    final packFilter = packId != null ? 'AND q.pack_id = $packId' : '';

    final sql =
        '''
      SELECT 
        q.id as q_id, q.pack_id, q.topic_id, q.question_uid, q.content_hash, 
        q.qtype, q.stem, q.options_json, q.correct_json, q.explanation, 
        q.reference, q.subtopic, q.difficulty, q.tags, q.media_json, q.is_active,
        snippet(question_fts, 0, '<b>', '</b>', '...', 10) as snippet_stem,
        snippet(question_fts, 1, '<b>', '</b>', '...', 10) as snippet_options,
        snippet(question_fts, 2, '<b>', '</b>', '...', 10) as snippet_explanation
      FROM question_fts
      INNER JOIN questions q ON q.id = question_fts.rowid
      WHERE question_fts MATCH '$q' AND q.is_active = 1 $packFilter
      ORDER BY bm25(question_fts, 10.0, 5.0, 2.0, 1.0) ASC, q.id ASC
      LIMIT $limit OFFSET $offset
    ''';

    final rows = await _db.customSelect(sql).get();

    return rows.map((row) {
      final qData = {
        'id': row.read<int>('q_id'),
        'pack_id': row.read<int>('pack_id'),
        'topic_id': row.read<int>('topic_id'),
        'question_uid': row.read<String>('question_uid'),
        'content_hash': row.read<String>('content_hash'),
        'qtype': row.read<String>('qtype'),
        'stem': row.read<String>('stem'),
        'options_json': row.read<String>('options_json'),
        'correct_json': row.read<String>('correct_json'),
        'explanation': row.read<String>('explanation'),
        'reference': row.read<String>('reference'),
        'subtopic': row.read<String>('subtopic'),
        'difficulty': row.read<int>('difficulty'),
        'tags': row.read<String>('tags'),
        'media_json': row.read<String>('media_json'),
        'is_active': row.read<bool>('is_active'),
      };

      final question = _db.questions.map(qData);

      return SearchResult(
        question: question,
        snippetStem: row.readNullable<String>('snippet_stem'),
        snippetOptions: row.readNullable<String>('snippet_options'),
        snippetExplanation: row.readNullable<String>('snippet_explanation'),
      );
    }).toList();
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(dbProvider));
});
