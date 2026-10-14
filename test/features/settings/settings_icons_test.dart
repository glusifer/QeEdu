import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every Settings row has a leading icon, so row text lines up down the
/// whole screen (device screenshots showed icon-less rows starting further
/// left).
void main() {
  test('each Settings row declares an icon before its title', () {
    final src = File(
      'lib/features/settings/presentation/settings_screen.dart',
    ).readAsStringSync();
    final rows = RegExp(r'\b(SwitchListTile|ListTile)\(').allMatches(src);
    expect(rows, isNotEmpty);
    for (final row in rows) {
      final head = src.substring(row.end, src.indexOf('title:', row.end));
      expect(
        head.contains('leading:') || head.contains('secondary:'),
        isTrue,
        reason: 'row at offset ${row.start}: ${row.group(0)}',
      );
    }
  });
}
