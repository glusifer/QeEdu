import 'dart:io';
import 'dart:convert';

void main() {
  const base64Png =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
  final bytes = base64Decode(base64Png);
  final dir = Directory('assets/images');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  File('assets/images/logo.png').writeAsBytesSync(bytes);
  print('Generated assets/images/logo.png via base64');
}
