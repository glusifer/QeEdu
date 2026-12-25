import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/stats/domain/session_display_helpers.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ru = lookupAppLocalizations(const Locale('ru'));

  group('modeLabel', () {
    test('maps known modes to English labels', () {
      expect(modeLabel(en, 'daily'), 'Daily Review');
      expect(modeLabel(en, 'custom'), 'Practice');
      expect(modeLabel(en, 'weak'), 'Weak Focus');
      expect(modeLabel(en, 'new'), 'New Cards');
      expect(modeLabel(en, 'chapter'), 'Chapter');
      expect(modeLabel(en, 'collection'), 'Collection'); // G-09
    });

    test('passes unknown modes through', () {
      expect(modeLabel(en, 'mystery'), 'mystery');
    });

    test('is localized', () {
      expect(modeLabel(ru, 'daily'), isNot('Daily Review'));
    });
  });

  group('formatDuration', () {
    test('returns a dash for null or non-positive', () {
      expect(formatDuration(en, null), '—');
      expect(formatDuration(en, 0), '—');
      expect(formatDuration(en, -5), '—');
    });

    test('formats seconds only under a minute', () {
      expect(formatDuration(en, 45000), '45s');
    });

    test('formats minutes and seconds', () {
      expect(formatDuration(en, 125000), '2m 5s');
      expect(formatDuration(en, 60000), '1m 0s');
    });

    test('is localized', () {
      expect(formatDuration(ru, 125000), isNot('2m 5s'));
    });
  });
}
