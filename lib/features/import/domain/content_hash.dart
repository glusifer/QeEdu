import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'parsed_pack.dart';

class ContentHash {
  static String _normalize(String input) {
    // Trim, collapse internal whitespace to a single space, lowercase
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  static String generate(ParsedQuestion question) => compute(
    type: question.type,
    stem: question.question,
    options: question.options,
    correct: question.correctIndices,
    explanation: question.explanation,
  );

  static String compute({
    required String type,
    required String stem,
    required List<String> options,
    required List<int> correct,
    required String explanation,
  }) {
    final stemNorm = _normalize(stem);
    final typeNorm = type.toLowerCase();

    // Normalize options and join with \x1f (unit separator)
    final optionsNorm = options.map(_normalize).join('\x1f');

    // Correct indices joined by comma
    final correctNorm = correct.join(',');

    final explanationNorm = _normalize(explanation);

    final payload =
        '$stemNorm|$typeNorm|$optionsNorm|$correctNorm|$explanationNorm';

    return sha256.convert(utf8.encode(payload)).toString();
  }
}
