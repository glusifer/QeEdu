/// The language to read [text] in, as a BCP-47 tag: the pack's own when it is
/// written in the alphabet of the text, otherwise the usual one for that
/// alphabet. A Russian pack can hold English words, and the other way round.
String speechLanguage(String text, String? packLanguage) {
  int letters(RegExp script) => script.allMatches(text).length;
  final latin = letters(_latin);
  final cyrillic = letters(_cyrillic);
  final arabic = letters(_arabic);

  final pack = packLanguage?.split('-').first.toLowerCase() ?? 'en';
  if (latin == 0 && cyrillic == 0 && arabic == 0) {
    return pack == 'en' ? _english : pack;
  }
  if (cyrillic > latin && cyrillic >= arabic) {
    return _inCyrillic.contains(pack) ? pack : 'ru';
  }
  if (arabic > latin) return _inArabic.contains(pack) ? pack : 'ar';
  return pack == 'en' || _notInLatin.contains(pack) ? _english : pack;
}

/// Transcriptions in the packs are British.
const _english = 'en-GB';

const _inCyrillic = {
  'ru',
  'uk',
  'be',
  'bg',
  'kk',
  'ky',
  'mk',
  'mn',
  'sr',
  'tg',
};
const _inArabic = {'ar', 'fa', 'ur', 'ps'};
const _notInLatin = {
  ..._inCyrillic,
  ..._inArabic,
  ...{'am', 'bn', 'el', 'he', 'hi', 'hy', 'ja', 'ka', 'km', 'ko', 'my'},
  ...{'ne', 'ta', 'te', 'th', 'zh'},
};

final _latin = RegExp(r'\p{Script=Latin}', unicode: true);
final _cyrillic = RegExp(r'\p{Script=Cyrillic}', unicode: true);
final _arabic = RegExp(r'\p{Script=Arabic}', unicode: true);
