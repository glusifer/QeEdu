import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/speech/domain/speech_language.dart';

/// Which language a text is read in.
void main() {
  for (final (text, pack, language) in [
    ('knife', 'en', 'en-GB'),
    ('knife', 'en-US', 'en-GB'),
    ('knife', null, 'en-GB'),
    ('Messer', 'de', 'de'),
    ('cuchillo', 'es-MX', 'es'),
    // English words in a pack for Russian or Arabic speakers.
    ('knife', 'ru', 'en-GB'),
    ('knife', 'ar', 'en-GB'),
    ('Что такое коррозия?', 'ru', 'ru'),
    ('Что такое коррозия?', 'en', 'ru'),
    ('Що таке корозія?', 'uk', 'uk'),
    ('ما هو التآكل؟', 'ar', 'ar'),
    ('ما هو التآكل؟', 'en', 'ar'),
    // The alphabet that most of the text uses.
    ('Какой стандарт действует вместо ISO?', 'en', 'ru'),
    ('What does the word «нож» mean?', 'ru', 'en-GB'),
    ('腐食とは何ですか', 'ja', 'ja'),
  ]) {
    test('"$text" in a pack in $pack: $language', () {
      expect(speechLanguage(text, pack), language);
    });
  }
}
