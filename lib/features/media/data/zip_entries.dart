import 'dart:io' as io;
import 'dart:math';

import 'package:archive/archive_io.dart';

/// The files in a zip, without folders, links and what macOS adds.
Iterable<ArchiveFile> zipFiles(Archive archive) => archive.files.where((f) {
  final base = f.name.split(RegExp(r'[/\\]')).last;
  return f.isFile &&
      !f.isSymbolicLink &&
      base.isNotEmpty &&
      !base.startsWith('.') &&
      !f.name.startsWith('__MACOSX');
});

/// The content of [entry], a block at a time. The archive package unpacks a
/// whole file into memory first, which a video is too large for, and a
/// prepared file too: a few kilobytes can unpack to gigabytes.
Iterable<List<int>> zipBlocks(ArchiveFile entry) sync* {
  final input = entry.rawContent!.getStream(decompress: false);
  final start = input.position;
  final blocks = _Blocks();
  final Sink<List<int>> sink;
  switch (entry.compression) {
    case CompressionType.deflate:
      sink = io.ZLibDecoder(raw: true).startChunkedConversion(blocks);
    case CompressionType.none || null:
      sink = blocks;
    case CompressionType.bzip2:
      throw const FormatException('bzip2 is not supported');
  }
  try {
    while (!input.isEOS) {
      // Small, because one block can unpack to a thousand times its size.
      sink.add(input.readBytes(min(16 * 1024, input.length)).toUint8List());
      yield* blocks.take();
    }
    sink.close();
    yield* blocks.take();
  } finally {
    input.setPosition(start);
  }
}

class _Blocks implements Sink<List<int>> {
  var _waiting = <List<int>>[];

  List<List<int>> take() {
    final taken = _waiting;
    _waiting = [];
    return taken;
  }

  @override
  void add(List<int> data) => _waiting.add(data);

  @override
  void close() {}
}
