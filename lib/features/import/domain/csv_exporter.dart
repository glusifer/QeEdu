import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:qe_edu/core/db/qe_database.dart';

class CsvExporter {
  static const List<String> _headers = [
    'id',
    'type',
    'question',
    'option_a',
    'option_b',
    'option_c',
    'option_d',
    'option_e',
    'option_f',
    'correct',
    'explanation',
    'topic',
    'subtopic',
    'difficulty',
    'tags',
    'reference',
    'image',
    'audio',
    'video',
  ];

  /// Safely prefixes cell values that start with hostile characters
  static String _sanitizeCell(String? value) {
    if (value == null || value.isEmpty) return '';
    if (value.startsWith('=') ||
        value.startsWith('+') ||
        value.startsWith('-') ||
        value.startsWith('@')) {
      return "'$value";
    }
    return value;
  }

  static String exportPack(
    Pack pack,
    List<Topic> topics,
    List<Question> questions,
  ) {
    final buffer = StringBuffer();

    buffer.writeln('# schema: qe-csv/1');
    buffer.writeln('# pack_id: ${pack.packUid}');
    buffer.writeln('# title: ${pack.title}');
    buffer.writeln('# version: ${pack.version}');
    buffer.writeln('# language: ${pack.language}');
    if (pack.certification.isNotEmpty) {
      buffer.writeln('# certification: ${pack.certification}');
    }
    if (pack.author.isNotEmpty) {
      buffer.writeln('# author: ${pack.author}');
    }
    if (pack.description.isNotEmpty) {
      buffer.writeln('# description: ${pack.description}');
    }

    final rows = <List<dynamic>>[];
    rows.add(_headers);

    // Map topic ID to topic name
    final topicMap = {for (var t in topics) t.id: t.name};

    // Sort questions by topic name, then question UID
    final sortedQuestions = List<Question>.from(questions)
      ..sort((a, b) {
        final tA = topicMap[a.topicId] ?? '';
        final tB = topicMap[b.topicId] ?? '';
        final tComp = tA.compareTo(tB);
        if (tComp != 0) return tComp;
        return a.questionUid.compareTo(b.questionUid);
      });

    for (final q in sortedQuestions) {
      final options = (jsonDecode(q.optionsJson) as List)
          .map((e) => e.toString())
          .toList();
      final correctIds = (jsonDecode(q.correctJson) as List)
          .map((e) => e.toString())
          .toList();

      // Map numerical correct IDs (0, 1) to letters (A, B)
      final correctLetters = correctIds
          .map((c) {
            final idx = int.tryParse(c);
            if (idx != null && idx >= 0 && idx < 26) {
              return String.fromCharCode(65 + idx); // 'A' is 65
            }
            return c;
          })
          .join(',');

      final row = [
        _sanitizeCell(q.questionUid),
        _sanitizeCell(q.qtype),
        _sanitizeCell(q.stem),
        _sanitizeCell(options.isNotEmpty ? options[0] : ''),
        _sanitizeCell(options.length > 1 ? options[1] : ''),
        _sanitizeCell(options.length > 2 ? options[2] : ''),
        _sanitizeCell(options.length > 3 ? options[3] : ''),
        _sanitizeCell(options.length > 4 ? options[4] : ''),
        _sanitizeCell(options.length > 5 ? options[5] : ''),
        _sanitizeCell(correctLetters),
        _sanitizeCell(q.explanation),
        _sanitizeCell(topicMap[q.topicId]),
        _sanitizeCell(q.subtopic),
        _sanitizeCell(q.difficulty.toString()),
        _sanitizeCell(q.tags),
        _sanitizeCell(q.reference),
        // Future extensions for media mapping
        '', '', '',
      ];
      rows.add(row);
    }

    final csvData = Csv().encode(rows);
    buffer.write(csvData);

    return buffer.toString();
  }
}
