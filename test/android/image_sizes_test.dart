import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Images are the easiest way to make the download large: the splash screen
/// alone once held twenty copies of the logo, 31 MB (audit N-U3).
void main() {
  test('images fit the size they are shown at', () {
    final images =
        [Directory('assets/images'), Directory('android/app/src/main/res')]
            .expand((d) => d.listSync(recursive: true))
            .whereType<File>()
            .where((f) => RegExp(r'\.(png|webp|jpg)$').hasMatch(f.path));
    expect(images, isNotEmpty);
    for (final image in images) {
      expect(image.lengthSync(), lessThan(250 * 1024), reason: image.path);
    }
    final all = images.fold(0, (sum, f) => sum + f.lengthSync());
    expect(all, lessThan(1024 * 1024));
  });
}
