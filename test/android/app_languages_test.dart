import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

void main() {
  test('Android offers every language the app is translated to (N-U2)', () {
    const main = 'android/app/src/main';
    expect(
      File('$main/AndroidManifest.xml').readAsStringSync(),
      contains('android:localeConfig="@xml/locales_config"'),
    );
    final offered = RegExp('<locale android:name="(.+?)"/>')
        .allMatches(File('$main/res/xml/locales_config.xml').readAsStringSync())
        .map((m) => m[1]);
    expect(
      offered,
      unorderedEquals(
        AppLocalizations.supportedLocales.map((l) => l.languageCode),
      ),
    );
  });
}
