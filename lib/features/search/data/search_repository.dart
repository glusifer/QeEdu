import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/daos/questions_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';

class SearchResult {
  /// The match and its surroundings, with `<b>` around the matched words.
  final String snippetStem;
  final String snippetExplanation;
  final QuestionWithTopic questionWithTopic;

  const SearchResult({
    required this.questionWithTopic,
    required this.snippetStem,
    required this.snippetExplanation,
  });

  Question get question => questionWithTopic.question;
}

class SearchRepository {
  final QeDatabase _db;

  SearchRepository(this._db);

  /// Turns what the user typed into an FTS5 query: every word has to occur,
  /// the end of a word may be missing. Each word is quoted, so terms such as
  /// `API-510`, `B31.3` or `NOT` are text and not query syntax.
  String toFtsQuery(String input) => input
      .split(RegExp(r'\s+'))
      .where((word) => word.contains(RegExp(r'[\p{L}\p{N}]', unicode: true)))
      .map((word) => '"${word.replaceAll('"', '""')}"*')
      .join(' AND ');

  Future<List<SearchResult>> search(String input, {int limit = 50}) async {
    final query = toFtsQuery(input);
    if (query.isEmpty) return const [];

    // Columns: stem=0, options=1, explanation=2, tags=3.
    final hits = await _db
        .customSelect(
          '''
          SELECT q.id AS id,
            snippet(question_fts, 0, '<b>', '</b>', '...', 10) AS stem,
            snippet(question_fts, 2, '<b>', '</b>', '...', 10) AS explanation
          FROM question_fts
          INNER JOIN questions q ON q.id = question_fts.rowid
          WHERE question_fts MATCH ? AND q.is_active = 1
          ORDER BY bm25(question_fts, 10.0, 5.0, 2.0, 1.0), q.id
          LIMIT ?
          ''',
          variables: [Variable.withString(query), Variable.withInt(limit)],
        )
        .get();

    final questions = await _db.questionsDao.getWithTopics([
      for (final hit in hits) hit.read<int>('id'),
    ]);
    return [
      for (final hit in hits)
        SearchResult(
          questionWithTopic: questions[hit.read<int>('id')]!,
          snippetStem: hit.read<String>('stem'),
          snippetExplanation: hit.read<String>('explanation'),
        ),
    ];
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(dbProvider));
});
