import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/data/video_size.dart';
import 'package:qe_edu/features/media/data/zip_entries.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';

final mediaStoreProvider = Provider<MediaStore>((ref) => MediaStore());

/// Where the files are; widgets need it to show them.
final mediaFolderProvider = FutureProvider<Directory>(
  (ref) => ref.watch(mediaStoreProvider).folder(),
);

/// The pictures and videos of all questions, as files in one folder.
///
/// A file is named after its content and never changes. The database says which
/// question shows which file; [collectGarbage] deletes the files nothing shows
/// any more.
class MediaStore {
  MediaStore({this.root, this.safetyCopies});

  /// Test overrides; the app's own folders by default.
  final Directory? root;
  final Directory? safetyCopies;

  /// A file name this store could have made. Names from a backup are checked
  /// against it, so none can point outside the folder.
  static final fileName = RegExp(
    '^[0-9a-f]{64}\\.(${MediaType.values.map((t) => t.extension).join('|')})\$',
  );

  static const _incoming = 'incoming_';

  /// The incoming folders in use by this run of the app.
  final Set<String> _open = {};

  Future<Directory>? _folder;

  /// In the app support folder: `app_flutter/` is part of the Android system
  /// backup. Its 25 MB limit covers everything, so with videos in there Android
  /// would stop saving the study data as well.
  Future<Directory> folder() => _folder ??= () async {
    final root = this.root ?? await getApplicationSupportDirectory();
    return Directory(p.join(root.path, 'media')).create(recursive: true);
  }();

  /// A new folder for files that may yet be thrown away: an import the learner
  /// hasn't confirmed. Ends with [adopt] or [discard].
  Future<Directory> openIncoming() async {
    final incoming = await (await folder()).createTemp(_incoming);
    _open.add(incoming.path);
    return incoming;
  }

  /// Keeps the files of [incoming]. Call it in the transaction that writes
  /// what refers to them, so [collectGarbage] can't come in between.
  Future<void> adopt(Directory incoming) async {
    final folder = await this.folder();
    if (await incoming.exists()) {
      await for (final entry in incoming.list()) {
        final name = p.basename(entry.path);
        if (entry is File && fileName.hasMatch(name)) {
          await entry.rename(p.join(folder.path, name));
        }
      }
    }
    await discard(incoming);
  }

  Future<void> discard(Directory incoming) async {
    _open.remove(incoming.path);
    if (await incoming.exists()) await incoming.delete(recursive: true);
  }

  /// The size in pixels, as it is shown: turned upright when the camera was
  /// held sideways. Null for a video that doesn't say. Throws a
  /// [MediaException] when an image can't be decoded.
  static Future<({int width, int height})?> measure(
    File file,
    MediaKind kind,
  ) => switch (kind) {
    MediaKind.image => _measureImage(file),
    MediaKind.video => videoSize(file),
  };

  static Future<({int width, int height})> _measureImage(File image) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromFilePath(image.path);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final size = (width: descriptor.width, height: descriptor.height);
      descriptor.dispose();
      buffer.dispose();
      if (size.width * size.height > maxPixels) {
        throw const MediaException(MediaProblem.tooLarge);
      }
      return size;
    } on MediaException {
      rethrow;
    } catch (_) {
      throw const MediaException(MediaProblem.damaged);
    }
  }

  /// PNG and WebP are decoded in full before they are scaled down, at 4 bytes
  /// a pixel.
  static const maxPixels = 50 * 1000 * 1000;

  /// The files that [db] refers to: those of packs and the learner's own.
  static const usedFilesSql = '''
    SELECT json_extract(m.value, '\$.file') AS file
    FROM questions, json_each(questions.media_json) AS m
    WHERE questions.media_json LIKE '%"file"%' AND m.type = 'object'
      AND json_extract(m.value, '\$.file') IS NOT NULL
    UNION
    SELECT path FROM attachments
  ''';

  /// Deletes the files that neither [db] nor a safety copy refers to, and what
  /// interrupted imports left. Undoing a deletion needs the files too, and
  /// safety copies don't contain them.
  Future<void> collectGarbage(QeDatabase db) async {
    try {
      final folder = await this.folder();
      final kept = await mediaOfBackups(
        safetyCopies ??
            Directory(
              p.join(
                (await getApplicationSupportDirectory()).path,
                safetyCopiesFolder,
              ),
            ),
      );
      await db.transaction(() async {
        final rows = await db.customSelect(usedFilesSql).get();
        kept.addAll([for (final row in rows) row.read<String>('file')]);
        await for (final entry in folder.list()) {
          final name = p.basename(entry.path);
          final unused = entry is File
              ? !kept.contains(name)
              : name.startsWith(_incoming) && !_open.contains(entry.path);
          if (unused) await entry.delete(recursive: true);
        }
      });
    } catch (e) {
      // Costs space, nothing else. Better than deleting on a guess.
      debugPrint('[Media] Cleaning up failed: $e');
    }
  }

  /// Name of the folder with the safety copies, next to the media folder.
  static const safetyCopiesFolder = 'SafetyBackups';

  /// The files that the backups in [folder] refer to. Throws when one can't be
  /// read, because then nobody knows.
  static Future<Set<String>> mediaOfBackups(Directory folder) async {
    final path = folder.path;
    return Isolate.run(() {
      final dir = Directory(path);
      if (!dir.existsSync()) return <String>{};
      return {
        for (final file in dir.listSync().whereType<File>())
          if (file.path.endsWith('.qebackup')) ..._readMediaOf(file),
      };
    });
  }

  /// The files that one backup refers to.
  static Future<List<String>> mediaOfBackup(File backup) {
    final path = backup.path;
    return Isolate.run(() => _readMediaOf(File(path)));
  }

  static List<String> _readMediaOf(File backup) {
    final input = InputFileStream(backup.path);
    try {
      final manifest = zipFiles(
        ZipDecoder().decodeStream(input),
      ).firstWhere((f) => f.name == 'manifest.json');
      final json = utf8.decode([for (final b in zipBlocks(manifest)) ...b]);
      final media = (jsonDecode(json) as Map<String, dynamic>)['media'];
      return (media as List? ?? const []).cast<String>();
    } finally {
      input.closeSync();
    }
  }
}
