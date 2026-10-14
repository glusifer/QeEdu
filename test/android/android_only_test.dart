import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The app ships on Android only (audit F-25). Generated plugin files for the
/// other platforms must not creep back into the repository.
void main() {
  test('the other platform folders are git-ignored', () {
    final ignored = File('.gitignore').readAsLinesSync();
    for (final dir in ['/ios/', '/linux/', '/macos/', '/windows/', '/web/']) {
      expect(ignored, contains(dir), reason: dir);
    }
  });
}
