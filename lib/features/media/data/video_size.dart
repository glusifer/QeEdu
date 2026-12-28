import 'dart:io';
import 'dart:typed_data';

/// The size of an MP4 or MOV [video] in pixels, turned the way it is shown.
/// Null when the file doesn't say, as in WebM: the video still plays, in a box
/// of the usual shape.
///
/// The file is a tree of boxes: 4 bytes length, 4 letters type, content. The
/// size is at `moov/trak/tkhd`, and a phone may write `moov` last.
Future<({int width, int height})?> videoSize(File video) async {
  final file = await video.open();
  try {
    return await _find(file, ['moov', 'trak', 'tkhd'], 0, await file.length());
  } on FileSystemException {
    return null;
  } finally {
    await file.close();
  }
}

Future<({int width, int height})?> _find(
  RandomAccessFile file,
  List<String> path,
  int start,
  int end,
) async {
  // A damaged file could hold millions of tiny boxes.
  for (var at = start, boxes = 0; at + 8 <= end && boxes < 1000; boxes++) {
    await file.setPosition(at);
    final head = ByteData.sublistView(await file.read(16));
    if (head.lengthInBytes < 8) return null;
    var content = at + 8;
    var length = head.getUint32(0);
    if (length == 1 && head.lengthInBytes == 16) {
      // Too long for 4 bytes.
      length = head.getUint32(8) * 0x100000000 + head.getUint32(12);
      content += 8;
    } else if (length == 0) {
      length = end - at;
    }
    final next = at + length;
    if (next < content || next > end) return null;
    if (String.fromCharCodes(Uint8List.sublistView(head, 4, 8)) == path.first) {
      if (path.length == 1) {
        await file.setPosition(content);
        return _trackSize(ByteData.sublistView(await file.read(96)));
      }
      final size = await _find(file, path.sublist(1), content, next);
      if (size != null) return size;
    }
    at = next;
  }
  return null;
}

/// Null for a sound track, whose size is 0.
({int width, int height})? _trackSize(ByteData box) {
  if (box.lengthInBytes < 1) return null;
  final matrix = box.getUint8(0) == 1 ? 52 : 40;
  if (box.lengthInBytes < matrix + 44) return null;
  // Both are fixed-point numbers with 16 bits behind the point.
  final width = box.getUint32(matrix + 36) >> 16;
  final height = box.getUint32(matrix + 40) >> 16;
  if (width == 0 || height == 0) return null;
  // A phone held upright stores the picture sideways and a quarter turn.
  final turned = box.getInt32(matrix) == 0 && box.getInt32(matrix + 4) != 0;
  return turned
      ? (width: height, height: width)
      : (width: width, height: height);
}
