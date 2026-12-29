import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';

import 'pack_validator.dart';
import 'parsed_pack.dart';
import 'validation_finding.dart';

class PackCsvParser {
  static const int maxFileSize = 25 * 1024 * 1024; // 25 MB
  static const int _maxQuestions = 50000;

  final PackValidator _validator = PackValidator();
  final List<ParsedQuestion> _questions = [];
  final Map<String, ParsedChapterIntro> _chapterIntros = {};
  ParsedMetadata? _metadata;
  String _schema = _schemas.first;

  static const _schemas = ['qe-csv/1', 'qe-csv/2', 'qe-csv/3'];

  /// The columns that name pictures and videos. What a file is shows its
  /// content, so either column of a pair takes both.
  static const _mediaColumns = {
    'image': MediaPlace.question,
    'video': MediaPlace.question,
    'explanation_image': MediaPlace.explanation,
    'explanation_video': MediaPlace.explanation,
  };

  Future<ParsedPack> parseString(String csvContent) async {
    // Basic limit
    if (_utf8Length(csvContent) > maxFileSize) {
      _validator.addError(FindingCode.e021, custom: 'Exceeds 25 MB');
      return _buildResult();
    }

    // Sanitize markdown fences if pasted directly from LLM
    String sanitizedContent = csvContent.trim();
    if (sanitizedContent.startsWith('```')) {
      final firstNewline = sanitizedContent.indexOf('\n');
      if (firstNewline != -1) {
        sanitizedContent = sanitizedContent.substring(firstNewline + 1);
      }
      if (sanitizedContent.endsWith('```')) {
        sanitizedContent = sanitizedContent
            .substring(0, sanitizedContent.length - 3)
            .trimRight();
      }
    }

    // Check delimiter by looking at first non-# line
    final headerLine = _firstLine(sanitizedContent);

    if (headerLine.trim().isEmpty) {
      _validator.addError(FindingCode.e008);
      return _buildResult();
    }

    final semicolons = headerLine.contains(';') && !headerLine.contains(',');
    if (semicolons) _validator.addWarning(FindingCode.w001);
    final delimiter = semicolons ? ';' : ',';

    final rows = Csv(
      lineDelimiter: '\n',
      fieldDelimiter: delimiter,
    ).decode(sanitizedContent.replaceAll('\r\n', '\n'));

    if (rows.isEmpty) {
      _validator.addError(FindingCode.e008);
      return _buildResult();
    }

    _processRows(rows, delimiter);

    return _buildResult();
  }

  /// The size of [text] as a file. Encoding a large one only to measure it
  /// costs as much memory again, so that is left for the unclear cases: a
  /// character takes one to three bytes.
  static int _utf8Length(String text) =>
      text.length > maxFileSize || text.length * 3 <= maxFileSize
      ? text.length
      : utf8.encode(text).length;

  /// The first line that isn't a # line, or an empty text.
  static String _firstLine(String content) {
    var start = 0;
    while (content.startsWith('#', start)) {
      final end = content.indexOf('\n', start);
      if (end == -1) return '';
      start = end + 1;
    }
    final end = content.indexOf('\n', start);
    return content.substring(start, end == -1 ? null : end);
  }

  void _processRows(List<List<dynamic>> rows, String delimiter) {
    bool headerFound = false;
    List<String> headers = [];
    int physicalLine = 0;

    final Map<String, String> metaDict = {};

    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      // Approximate physical line by counting newlines in previous rows if we wanted to be perfectly precise,
      // but for simplicity, we map row index to line number. If fields have newlines, row index != line number.
      // We will just use row index + 1 for now.
      physicalLine = i + 1;

      if (!headerFound) {
        if (row.isNotEmpty && row.first.toString().startsWith('#')) {
          _parseMetaLine(row.join(delimiter), metaDict, physicalLine);
          continue;
        }

        // This must be the header
        headerFound = true;
        headers = row.map((e) => e.toString().trim().toLowerCase()).toList();

        _validateMetadata(metaDict);
        _validateHeaders(headers, physicalLine);
        // The # lines and the header are not questions (N-01).
        if (rows.length - physicalLine > _maxQuestions) {
          _validator.addError(FindingCode.e021, custom: 'Exceeds 50k rows');
          return;
        }
        continue;
      }

      // Data row
      if (row.length == 1 && row.first.toString().startsWith('#')) {
        _validator.addError(FindingCode.e003, row: physicalLine);
        continue;
      }

      _parseDataRow(row, headers, physicalLine);
    }

    if (!headerFound) {
      _validator.addError(FindingCode.e008);
    }
  }

  void _parseMetaLine(String line, Map<String, String> metaDict, int rowNum) {
    final match = RegExp(r'^#\s*([^:]+):\s*(.*)$').firstMatch(line);
    if (match != null) {
      final key = match.group(1)!.trim().toLowerCase();
      final value = match.group(2)!.trim();
      metaDict[key] = value;
    }
  }

  void _validateMetadata(Map<String, String> metaDict) {
    final schema = metaDict['schema'];
    if (schema == null) {
      _validator.addError(FindingCode.e001);
    } else if (!_schemas.contains(schema)) {
      _validator.addError(FindingCode.e002, value: schema);
    } else {
      _schema = schema;
    }

    if (_schema == 'qe-csv/1' && metaDict.containsKey('overview')) {
      _validator.addWarning(FindingCode.w211);
    }

    final packId = metaDict['pack_id'];
    if (packId == null || !RegExp(r'^[a-z0-9-]{3,64}$').hasMatch(packId)) {
      _validator.addError(FindingCode.e004, value: packId);
    }

    final title = metaDict['title'];
    if (title == null || title.isEmpty || title.length > 120) {
      _validator.addError(FindingCode.e005, value: title);
    }

    final versionStr = metaDict['version'];
    int version = 1;
    if (versionStr == null ||
        int.tryParse(versionStr) == null ||
        int.parse(versionStr) <= 0) {
      _validator.addError(FindingCode.e006, value: versionStr);
    } else {
      version = int.parse(versionStr);
    }

    final language = metaDict['language'];
    if (language == null ||
        !RegExp(r'^[a-z]{2,3}(-[A-Za-z0-9-]+)?$').hasMatch(language)) {
      _validator.addError(FindingCode.e007, value: language);
    }

    // Warn unknown keys
    const knownKeys = {
      'schema',
      'pack_id',
      'title',
      'version',
      'language',
      'certification',
      'author',
      'description',
      'license',
      'source',
      'created',
      'updated',
      'overview',
    };
    for (final key in metaDict.keys) {
      if (!knownKeys.contains(key)) {
        _validator.addWarning(FindingCode.w002, col: key);
      }
    }

    if (!_validator.hasErrors) {
      _metadata = ParsedMetadata(
        packId: packId!,
        title: title!,
        version: version,
        language: language!,
        certification: metaDict['certification'] ?? '',
        author: metaDict['author'] ?? '',
        description: metaDict['description'] ?? '',
        overview: _schema == 'qe-csv/1' ? '' : (metaDict['overview'] ?? ''),
      );
    }
  }

  void _validateHeaders(List<String> headers, int rowNum) {
    const required = {
      'id',
      'type',
      'question',
      'option_a',
      'option_b',
      'correct',
    };
    final missing = required.difference(headers.toSet());
    for (final req in missing) {
      _validator.addError(FindingCode.e010, custom: 'Missing: $req');
    }

    final known = {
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
      'chapter_summary',
      'chapter_key_points',
      'chapter_why',
      if (_schema == 'qe-csv/3') ..._mediaColumns.keys,
    };
    for (final h in headers) {
      if (h.isNotEmpty && !known.contains(h)) {
        _validator.addWarning(FindingCode.w003, col: h);
      }
    }
  }

  final Set<String> _seenIds = {};

  void _parseDataRow(List<dynamic> row, List<String> headers, int rowNum) {
    if (row.length != headers.length) {
      _validator.addError(
        FindingCode.e020,
        row: rowNum,
        custom:
            'expected ${headers.length} fields like the header row, '
            'found ${row.length}',
      );
      return;
    }

    final map = <String, String>{};
    for (int i = 0; i < headers.length; i++) {
      map[headers[i]] = row[i].toString().trim();
    }

    final id = map['id'] ?? '';
    if (id.isEmpty || !RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id)) {
      _validator.addError(FindingCode.e012, row: rowNum, value: id);
    } else if (_seenIds.contains(id)) {
      _validator.addError(FindingCode.e011, row: rowNum, value: id);
    }
    _seenIds.add(id);

    String type = (map['type'] ?? '').toLowerCase();
    if (type.isEmpty) {
      type = QTypes.single;
      _validator.addWarning(FindingCode.w101, row: rowNum);
    } else if (![
      QTypes.single,
      QTypes.multi,
      QTypes.truefalse,
    ].contains(type)) {
      _validator.addWarning(FindingCode.w101, row: rowNum, value: type);
      type = QTypes.single;
    }

    final question = map['question'] ?? '';
    if (question.isEmpty || question.length > 2000) {
      _validator.addError(FindingCode.e013, row: rowNum);
    }

    final optionKeys = [
      'option_a',
      'option_b',
      'option_c',
      'option_d',
      'option_e',
      'option_f',
    ];
    final options = <String>[];
    bool gapFound = false;
    for (int i = 0; i < optionKeys.length; i++) {
      final opt = map[optionKeys[i]] ?? '';
      if (opt.isNotEmpty) {
        if (gapFound) {
          _validator.addError(FindingCode.e014, row: rowNum);
          break;
        }
        options.add(opt);
      } else {
        gapFound = true;
      }
    }

    if (type == QTypes.truefalse) {
      if (options.isNotEmpty) {
        _validator.addWarning(FindingCode.w104, row: rowNum);
      }
      options.clear();
      options.addAll(['True', 'False']);
    } else if (options.length < 2) {
      _validator.addError(FindingCode.e015, row: rowNum);
    }

    final correctRaw = (map['correct'] ?? '').toLowerCase();
    final correctIndices = <int>[];
    if (type == QTypes.truefalse) {
      if (correctRaw == 'a' || correctRaw == 'true') {
        correctIndices.add(0);
      } else if (correctRaw == 'b' || correctRaw == 'false') {
        correctIndices.add(1);
      } else {
        _validator.addError(FindingCode.e016, row: rowNum, value: correctRaw);
      }
    } else {
      final parts = correctRaw
          .split(';')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty);
      for (final p in parts) {
        if (p.length == 1) {
          final int index = p.codeUnitAt(0) - 'a'.codeUnitAt(0);
          if (index >= 0 && index < options.length) {
            correctIndices.add(index);
          } else {
            _validator.addError(FindingCode.e016, row: rowNum, value: p);
          }
        } else {
          _validator.addError(FindingCode.e016, row: rowNum, value: p);
        }
      }
    }

    if (type == QTypes.single || type == QTypes.truefalse) {
      if (correctIndices.length != 1) {
        _validator.addError(FindingCode.e017, row: rowNum);
      }
    } else if (type == 'multi') {
      if (correctIndices.isEmpty || correctIndices.length == options.length) {
        _validator.addError(FindingCode.e018, row: rowNum);
      }
    }

    final explanation = map['explanation'] ?? '';
    if (explanation.isEmpty) {
      _validator.addWarning(FindingCode.w105, row: rowNum);
    }

    int difficulty = 3;
    final diffStr = map['difficulty'] ?? '';
    if (diffStr.isNotEmpty) {
      final parsed = int.tryParse(diffStr);
      if (parsed == null || parsed < 1 || parsed > 5) {
        _validator.addWarning(FindingCode.w102, row: rowNum, value: diffStr);
      } else {
        difficulty = parsed;
      }
    }

    final tagsStr = map['tags'] ?? '';
    var tags = tagsStr
        .split(';')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    if (tags.length > 20) {
      _validator.addWarning(FindingCode.w103, row: rowNum);
      tags = tags.sublist(0, 20);
    }

    final media = _parseMedia(map, rowNum);
    if ((map['audio'] ?? '').isNotEmpty) {
      _validator.addWarning(FindingCode.w107, row: rowNum);
    }

    final topic = (map['topic'] ?? '').isEmpty ? 'General' : map['topic']!;

    if (_schema != 'qe-csv/1') {
      final sum = map['chapter_summary'] ?? '';
      final kp = map['chapter_key_points'] ?? '';
      final why = map['chapter_why'] ?? '';

      if (sum.isNotEmpty || kp.isNotEmpty || why.isNotEmpty) {
        if (_chapterIntros.containsKey(topic)) {
          final existing = _chapterIntros[topic]!;
          if (sum.isNotEmpty && existing.summary != sum ||
              kp.isNotEmpty && existing.keyPoints != kp ||
              why.isNotEmpty && existing.whyEssential != why) {
            _validator.addWarning(FindingCode.w210, row: rowNum, value: topic);
          }
        } else {
          _chapterIntros[topic] = ParsedChapterIntro(
            summary: sum,
            keyPoints: kp,
            whyEssential: why,
          );
        }
      } else if (!_chapterIntros.containsKey(topic)) {
        _chapterIntros[topic] = const ParsedChapterIntro();
      }
    }

    if (!_validator.hasErrors) {
      _questions.add(
        ParsedQuestion(
          id: id,
          type: type,
          question: question,
          options: options,
          correctIndices: correctIndices,
          explanation: explanation,
          topic: topic,
          subtopic: map['subtopic'] ?? '',
          difficulty: difficulty,
          tags: tags,
          reference: map['reference'] ?? '',
          media: media,
          rowNumber: rowNum,
        ),
      );
    }
  }

  /// The files a row names, `;`-separated, as paths inside the pack's zip.
  List<MediaItem> _parseMedia(Map<String, String> row, int rowNum) {
    final media = <MediaItem>[];
    for (final MapEntry(key: column, value: place) in _mediaColumns.entries) {
      if (place == MediaPlace.explanation && _schema != 'qe-csv/3') continue;
      for (final cell in (row[column] ?? '').split(';')) {
        final name = cell.trim().replaceAll(r'\', '/');
        if (name.isEmpty) continue;
        if (RegExp('^https?://', caseSensitive: false).hasMatch(name)) {
          _validator.addWarning(
            FindingCode.w109,
            row: rowNum,
            col: column,
            value: name,
          );
        } else if (name.startsWith('/') ||
            name.contains(':') ||
            name.split('/').contains('..')) {
          _validator.addError(
            FindingCode.e019,
            row: rowNum,
            col: column,
            value: name,
          );
        } else {
          media.add(MediaItem(name: name, place: place));
        }
      }
    }
    return media;
  }

  ParsedPack _buildResult() {
    return ParsedPack(
      metadata: _metadata,
      questions: _questions,
      chapterIntros: _chapterIntros,
      findings: _validator.findings,
    );
  }
}
