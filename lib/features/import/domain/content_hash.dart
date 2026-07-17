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

  static String generate(ParsedQuestion question) {
    final stemNorm = _normalize(question.question);
    final typeNorm = question.type.toLowerCase();
    
    // Normalize options and join with \x1f (unit separator)
    final optionsNorm = question.options.map(_normalize).join('\x1f');
    
    // Correct indices joined by comma
    final correctNorm = question.correctIndices.join(',');
    
    final explanationNorm = _normalize(question.explanation);

    final payload = '$stemNorm|$typeNorm|$optionsNorm|$correctNorm|$explanationNorm';
    
    return sha256.convert(utf8.encode(payload)).toString();
  }
}
