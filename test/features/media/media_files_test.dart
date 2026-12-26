import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/zip_entries.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';

import '../../support/media_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('media_files_test'));
  tearDown(() => root.deleteSync(recursive: true));

  Matcher throwsProblem(MediaProblem problem) => throwsA(
    isA<MediaException>().having((e) => e.problem, 'problem', problem),
  );

  test('the content tells the type, not the name', () {
    expect(MediaType.of(fixture('crack.png')), MediaType.png);
    expect(MediaType.of(fixture('sideways.jpg')), MediaType.jpeg);
    expect(MediaType.of(fixture('welding.gif')), MediaType.gif);
    expect(MediaType.of(fixture('welding.mp4')), MediaType.mp4);
    expect(MediaType.of('RIFF1234WEBPVP8 '.codeUnits), MediaType.webp);
    expect(MediaType.of('\x00\x00\x00\x18ftypheic'.codeUnits), MediaType.heic);
    expect(MediaType.of('\x1A\x45\xDF\xA3aaaa'.codeUnits), MediaType.webm);
    for (final other in ['<svg xmlns="a">  ', '%PDF-1.7 ........', '', 'BZ']) {
      expect(MediaType.of(other.codeUnits), isNull, reason: other);
    }
  });

  test('the same content is one file', () {
    final a = copyMedia([fixture('crack.png')], root);
    final b = copyMedia(fixture('crack.png').map((b) => [b]), root);
    expect(a.file, b.file);
    expect(MediaStore.fileName.hasMatch(a.file), isTrue);
    expect(
      File('${root.path}/${a.file}').readAsBytesSync(),
      fixture('crack.png'),
    );
    expect(root.listSync(), hasLength(1));
  });

  test('a file the app cannot show leaves nothing behind', () {
    expect(
      () => copyMedia(['just some text here'.codeUnits], root),
      throwsProblem(MediaProblem.unsupported),
    );
    expect(root.listSync(), isEmpty);
  });

  test('a small zip that unpacks to a huge picture stops at the limit', () {
    final blank = List.filled(1024 * 1024, 0);
    final huge = [
      ...fixture('crack.png').take(16),
      for (var i = 0; i < 60; i++) ...blank,
    ];
    final zip = zipWith(root, 'bomb.zip', {'a.png': huge});
    expect(zip.lengthSync(), lessThan(1024 * 1024));
    final input = InputFileStream(zip.path);
    final entry = zipFiles(ZipDecoder().decodeStream(input)).single;

    var read = 0;
    final blocks = zipBlocks(entry).map((b) {
      read += b.length;
      return b;
    });
    expect(() => copyMedia(blocks, root), throwsProblem(MediaProblem.tooLarge));
    // Not unpacked in full first: 20 MB is the limit for a picture.
    expect(read, lessThan(40 * 1024 * 1024));
    input.closeSync();
  });

  test('a photo taken sideways is measured the way it is shown', () async {
    // 60 x 40 in the file, with the note "turn by 90 degrees".
    final size = await MediaStore.measure(
      File('test/fixtures/media/sideways.jpg'),
      MediaKind.image,
    );
    expect(size, (width: 40, height: 60));
  });

  test('a video is measured the way it is shown', () async {
    final bytes = Uint8List.fromList(fixture('welding.mp4'));
    Future<({int width, int height})?> measure(List<int> content) =>
        MediaStore.measure(
          File('${root.path}/v.mp4')..writeAsBytesSync(content),
          MediaKind.video,
        );
    expect(await measure(bytes), (width: 480, height: 300));

    // A phone held upright: the same picture with a quarter turn.
    final box = String.fromCharCodes(bytes).indexOf('tkhd');
    final turned = Uint8List.fromList(bytes);
    ByteData.sublistView(turned, box + 44)
      ..setInt32(0, 0)
      ..setInt32(4, 1 << 16)
      ..setInt32(12, -1 << 16)
      ..setInt32(16, 0);
    expect(await measure(turned), (width: 300, height: 480));

    // Cut off anywhere, or something else: no size, and no error.
    for (final length in [0, 4, 12, box + 10, box + 60]) {
      expect(await measure(bytes.sublist(0, length)), isNull);
    }
    expect(await measure(List.filled(5000, 0)), isNull);
  });

  test('a damaged picture is refused', () async {
    final file = File('${root.path}/a.png')
      ..writeAsBytesSync(fixture('crack.png').take(20).toList());
    await expectLater(
      MediaStore.measure(file, MediaKind.image),
      throwsProblem(MediaProblem.damaged),
    );
  });

  test('media_json survives a round trip, and old values do no harm', () {
    const item = MediaItem(
      name: 'a "quoted" name.png',
      place: MediaPlace.explanation,
      file: 'x.png',
      bytes: 5,
      width: 2,
      height: 1,
    );
    final back = MediaItem.decodeList(MediaItem.encodeList([item])).single;
    expect(back.toJson(), item.toJson());
    expect(back.aspectRatio, 2);

    // Older versions stored bare names, unescaped.
    for (final old in ['', '[]', '["a.png"]', '["a "b".png"]']) {
      expect(MediaItem.decodeList(old), isEmpty, reason: old);
    }
  });
}
