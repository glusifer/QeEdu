import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

/// A real file of each kind, see test/fixtures/media.
List<int> fixture(String name) =>
    File('test/fixtures/media/$name').readAsBytesSync();

/// Writes a zip with [entries] to [folder].
File zipWith(Directory folder, String name, Map<String, List<int>> entries) {
  final archive = Archive();
  entries.forEach((path, bytes) => archive.add(ArchiveFile.bytes(path, bytes)));
  return File(p.join(folder.path, name))
    ..writeAsBytesSync(ZipEncoder().encode(archive));
}

/// A pack in the CSV version that can show media with the explanation.
/// [rows] are `id,question,image,video,explanation_image`.
String mediaCsv(List<String> rows, {int version = 1, String schema = '3'}) =>
    '''
# schema: qe-csv/$schema
# pack_id: welding
# title: Welding
# version: $version
# language: en
type,option_a,option_b,correct,explanation,id,question,image,video,explanation_image
${rows.map((r) => 'single,Yes,No,A,Because,$r').join('\n')}''';
