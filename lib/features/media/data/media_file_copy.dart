import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';

/// Why a file can't be used in a question.
enum MediaProblem { unsupported, tooLarge, damaged }

class MediaException implements Exception {
  const MediaException(this.problem);

  final MediaProblem problem;

  @override
  String toString() => switch (problem) {
    MediaProblem.unsupported =>
      'not a supported type (PNG, JPEG, GIF, WebP, BMP, HEIC, MP4, WebM)',
    MediaProblem.tooLarge => 'too large (pictures up to 20 MB, videos 100 MB)',
    MediaProblem.damaged => 'damaged',
  };
}

typedef MediaCopy = ({String file, MediaType type, int bytes});

/// Writes [source] to [folder] under a name made from its content, so the same
/// picture in fifty questions is one file. Reads no more than a block at a
/// time and stops at the size limit, whatever the source says about its size.
///
/// Throws a [MediaException] when the app can't use the file.
MediaCopy copyMedia(Iterable<List<int>> source, Directory folder) {
  final part = File('${folder.path}/part');
  final out = part.openSync(mode: FileMode.write);
  final header = <int>[];
  final digest = _DigestSink();
  final hash = sha256.startChunkedConversion(digest);
  MediaType? type;
  var bytes = 0;
  try {
    for (final block in source) {
      if (header.length < MediaType.headerLength) {
        header.addAll(block.take(MediaType.headerLength - header.length));
      }
      bytes += block.length;
      if (type == null && header.length == MediaType.headerLength) {
        type = MediaType.of(header);
        if (type == null) throw const MediaException(MediaProblem.unsupported);
      }
      if (type != null && bytes > type.maxBytes) {
        throw const MediaException(MediaProblem.tooLarge);
      }
      hash.add(block);
      out.writeFromSync(block);
    }
    // No picture is this short.
    if (type == null) throw const MediaException(MediaProblem.unsupported);
  } catch (_) {
    out.closeSync();
    part.deleteSync();
    rethrow;
  }
  out.closeSync();
  hash.close();
  final file = '${digest.value}.${type.extension}';
  part.renameSync('${folder.path}/$file');
  return (file: file, type: type, bytes: bytes);
}

/// The content of [file], a block at a time.
Iterable<List<int>> fileBlocks(File file) sync* {
  final input = file.openSync();
  try {
    while (true) {
      final block = input.readSync(64 * 1024);
      if (block.isEmpty) return;
      yield block;
    }
  } finally {
    input.closeSync();
  }
}

class _DigestSink implements Sink<Digest> {
  late final Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
