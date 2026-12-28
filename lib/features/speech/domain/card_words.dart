import 'dart:convert';

import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';

/// The English words a card asks about, without their transcription and
/// translation: "knife /naɪf/" is "knife". Empty for an ordinary question.
List<String> questionWords(Question q) =>
    _words(q.stem, isOwn: isOwnUid(q.questionUid), qtype: q.qtype);

/// The English words of the right answer, when the question shows a
/// translation or a gap instead. Hearing one gives the answer away.
List<String> answerWords(Question q) {
  final asksForWord = _gap.hasMatch(q.stem) || _otherScript.hasMatch(q.stem);
  if (!asksForWord || questionWords(q).isNotEmpty) return const [];
  try {
    final options = (jsonDecode(q.optionsJson) as List).cast<String>();
    final correct = (jsonDecode(q.correctJson) as List).cast<int>();
    return {
      for (final i in correct)
        ..._words(options[i], isOwn: isOwnUid(q.questionUid), qtype: q.qtype),
    }.toList();
  } catch (_) {
    // The card itself says that its options can't be read.
    return const [];
  }
}

/// What to read aloud on a card without words of its own: the whole question.
/// Null for a vocabulary card.
String? questionToRead(Question q) {
  // "нож", whose answer is said later. "Какой стандарт?" is a question.
  final isTranslation =
      !_latin.hasMatch(q.stem) &&
      !q.stem.contains('?') &&
      q.stem.trim().split(RegExp(r'\s+')).length <= _maxWords &&
      answerWords(q).isNotEmpty;
  final isVocabulary = isTranslation || questionWords(q).isNotEmpty;
  if (isVocabulary || !_letter.hasMatch(q.stem)) return null;
  // A pause, where the voice would say "underscore".
  return q.stem.replaceAll(RegExp('_{2,}'), ' … ').trim();
}

/// More words than this are a sentence, unless a transcription follows.
const _maxWords = 4;

/// "/naɪf/" or "[naɪf]". A space has to come first: "and/or" has none.
final _transcription = RegExp(r'(?<!\S)(?:/[^\s/][^/\n]*/|\[[^\]\n]+\])');
final _brackets = RegExp(r'\([^()\n]*\)');
final _gap = RegExp(r'__|(?:\.{3}|…)(?=.*\S)');

/// A letter of another alphabet, such as Cyrillic or Arabic.
final _otherScript = RegExp(
  r'(?!\p{Script=Latin})(?!\p{Script=Common})\p{L}',
  unicode: true,
);
final _letter = RegExp(r'\p{L}', unicode: true);
final _latin = RegExp(r'\p{Script=Latin}', unicode: true);
final _latinRun = RegExp(
  r"\p{Script=Latin}[\p{Script=Latin}\p{M}'’ -]*",
  unicode: true,
);
final _lowerCase = RegExp(r'\p{Ll}', unicode: true);
final _listNumber = RegExp(r'^\s*\d+[.)]\s+');
final _edges = RegExp(r'^[\s,;:"«»“”„–—-]+|[\s,;:"«»“”„–—-]+$', unicode: true);

List<String> _words(String text, {required bool isOwn, required String qtype}) {
  if (_gap.hasMatch(text)) return const [];
  // Both say that this is a word, whatever its length.
  final isWord = isOwn || _transcription.hasMatch(text);
  if (!isWord && qtype == QTypes.truefalse) return const [];

  final found = <String>{};
  for (final line in text.split('\n')) {
    final plain = line
        .replaceAll(_brackets, ' ')
        .replaceAll(_transcription, ' ')
        .replaceFirst(_listNumber, '');
    final mixed = _otherScript.hasMatch(plain);
    final parts = mixed
        ? _latinRun.allMatches(plain).map((m) => m[0]!)
        // What follows a dash explains the word.
        : plain
              .split(RegExp('[·;|]'))
              .map((p) => p.split(RegExp(' [–—-] '))[0]);
    for (final part in parts) {
      final word = part
          .replaceAll(_edges, '')
          .replaceAll(RegExp(r'\s*/\s*'), ', ')
          .replaceAll(RegExp(r'\s+'), ' ');
      if (!_latin.hasMatch(word)) continue;
      if (!isWord) {
        final isSentence =
            word.endsWith('?') || word.split(' ').length > _maxWords;
        // An abbreviation or a unit in a Russian sentence.
        final isShort = word.length < 3 || !_lowerCase.hasMatch(word);
        if (mixed && (isSentence || isShort)) continue;
        // One line is no word, so the text is an ordinary question.
        if (isSentence) return const [];
      }
      found.add(word);
    }
  }
  return found.toList();
}
