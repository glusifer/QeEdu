import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every translated text is used, so nobody translates in vain', () {
    final code = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.contains('app_localizations'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    final used = RegExp(r'\w+').allMatches(code).map((m) => m[0]).toSet();
    final texts =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    expect(
      texts.keys.where((key) => !key.startsWith('@') && !used.contains(key)),
      isEmpty,
    );
  });
}
