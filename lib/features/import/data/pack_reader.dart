import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/import/domain/validation_finding.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/zip_entries.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';

final packReaderProvider = Provider<PackReader>(
  (ref) => PackReader(ref.watch(dbProvider), ref.watch(mediaStoreProvider)),
);

/// A pack that was read but not imported yet.
class PackToImport {
  const PackToImport(this.pack, [this.media]);

  final ParsedPack pack;

  /// Its pictures and videos, for [MediaStore.adopt] or [MediaStore.discard];
  /// null when it came with none.
  final Directory? media;
}

/// What the zip had for one name in the CSV.
typedef _Found = ({MediaCopy? copy, MediaProblem? problem});

/// Reads a pack: CSV text, or a zip with the CSV and the pictures and videos
/// it names.
class PackReader {
  const PackReader(this._db, this._store);

  final QeDatabase _db;
  final MediaStore _store;

  /// Together with the limit per file, this keeps a pack from filling the
  /// phone.
  static const maxMediaBytes = 500 * 1024 * 1024;

  Future<PackToImport> readFile(String path) async {
    if (!await _isZip(File(path))) {
      return readText(await File(path).readAsString());
    }
    final incoming = await _store.openIncoming();
    try {
      final (pack, found) = await _unpack(path, incoming.path);
      final resolved = await _resolve(pack, found, incoming);
      if (!resolved.hasErrors && found.values.any((f) => f.copy != null)) {
        return PackToImport(resolved, incoming);
      }
      await _store.discard(incoming);
      return PackToImport(resolved);
    } catch (_) {
      await _store.discard(incoming);
      rethrow;
    }
  }

  Future<PackToImport> readText(String csv) async {
    final pack = await Isolate.run(() => PackCsvParser().parseString(csv));
    return PackToImport(await _resolve(pack, const {}, null));
  }

  static Future<bool> _isZip(File file) async {
    final start = await file.openRead(0, 4).expand((b) => b).toList();
    return start.length == 4 &&
        start[0] == 0x50 &&
        start[1] == 0x4B &&
        start[2] == 3 &&
        start[3] == 4;
  }

  static Future<(ParsedPack, Map<String, _Found>)> _unpack(
    String zip,
    String folder,
  ) => Isolate.run(() async {
    final input = InputFileStream(zip);
    try {
      final files = zipFiles(ZipDecoder().decodeStream(input)).toList();
      final csvs = files.where((f) => f.name.toLowerCase().endsWith('.csv'));
      if (csvs.length != 1) {
        return (
          _failed(FindingCode.e023, 'found ${csvs.length}'),
          <String, _Found>{},
        );
      }
      final bytes = BytesBuilder(copy: false);
      for (final block in zipBlocks(csvs.single)) {
        bytes.add(block);
        if (bytes.length > PackCsvParser.maxFileSize) {
          return (
            _failed(FindingCode.e021, 'Exceeds 25 MB'),
            <String, _Found>{},
          );
        }
      }
      final pack = await PackCsvParser().parseString(
        utf8.decode(bytes.takeBytes()),
      );
      return (
        pack,
        pack.hasErrors
            ? <String, _Found>{}
            : _copyNamed(pack, files, csvs.single, Directory(folder)),
      );
    } finally {
      input.closeSync();
    }
  });

  static ParsedPack _failed(FindingCode code, String message) => ParsedPack(
    questions: const [],
    findings: [ValidationFinding(code: code, customMessage: message)],
  );

  /// Unpacks the files that the questions of [pack] name, and no others.
  static Map<String, _Found> _copyNamed(
    ParsedPack pack,
    List<ArchiveFile> files,
    ArchiveFile csv,
    Directory folder,
  ) {
    final find = _finder(files, csv);
    final names = {
      for (final q in pack.questions)
        for (final m in q.media) m.name,
    };
    final found = <String, _Found>{};
    final byEntry = <ArchiveFile, _Found>{};
    var total = 0;
    for (final name in names) {
      final entry = find(name);
      if (entry == null) continue;
      found[name] = byEntry[entry] ??= () {
        try {
          final copy = copyMedia(zipBlocks(entry), folder);
          total += copy.bytes;
          return (copy: copy, problem: null);
        } on MediaException catch (e) {
          return (copy: null, problem: e.problem);
        } on FormatException {
          return (copy: null, problem: MediaProblem.damaged);
        }
      }();
      if (total > maxMediaBytes) {
        throw const FormatException(
          'The pictures and videos take more than 500 MB',
        );
      }
    }
    return found;
  }

  /// Finds a file the way an author expects: from the folder of the CSV, or by
  /// its bare name wherever it is, as long as only one file has that name.
  /// Capital letters don't matter, because Windows ignores them too.
  static ArchiveFile? Function(String name) _finder(
    List<ArchiveFile> files,
    ArchiveFile csv,
  ) {
    String key(String path) =>
        p.posix.normalize(path.replaceAll(r'\', '/')).toLowerCase();
    final base = p.posix.dirname(key(csv.name));
    final byPath = <String, ArchiveFile>{};
    final byName = <String, ArchiveFile?>{};
    for (final file in files) {
      final path = key(file.name);
      byPath[path] = file;
      byName.update(p.posix.basename(path), (_) => null, ifAbsent: () => file);
    }
    return (name) =>
        byPath[key(p.posix.join(base, name))] ??
        byPath[key(name)] ??
        byName[p.posix.basename(key(name))];
  }

  /// Fills in the files of [pack] and reports those it can't have.
  Future<ParsedPack> _resolve(
    ParsedPack pack,
    Map<String, _Found> found,
    Directory? incoming,
  ) async {
    if (pack.hasErrors || pack.questions.every((q) => q.media.isEmpty)) {
      return pack;
    }
    final files = <String, MediaItem>{};
    final problems = <String, MediaProblem>{};
    for (final MapEntry(key: name, value: (:copy, :problem)) in found.entries) {
      if (copy == null) {
        problems[name] = problem!;
        continue;
      }
      try {
        final size = await MediaStore.measure(
          File(p.join(incoming!.path, copy.file)),
          copy.type.kind,
        );
        files[name] = MediaItem(
          name: name,
          place: MediaPlace.question,
          file: copy.file,
          kind: copy.type.kind,
          bytes: copy.bytes,
          width: size?.width,
          height: size?.height,
        );
      } on MediaException catch (e) {
        problems[name] = e.problem;
      }
    }
    // The CSV alone may be an update of a pack whose pictures are here already.
    final installed = await _installedMedia(pack.metadata!.packId);

    final findings = [...pack.findings];
    final questions = [
      for (final q in pack.questions)
        q.media.isEmpty
            ? q
            : q.withMedia([
                for (final m in q.media)
                  if (files[m.name] ??
                          (problems.containsKey(m.name)
                              ? null
                              : installed[m.name])
                      case final file?)
                    m.withFileOf(file)
                  else
                    _reported(m, problems[m.name], q.rowNumber, findings),
              ]),
    ];
    return ParsedPack(
      metadata: pack.metadata,
      questions: questions,
      chapterIntros: pack.chapterIntros,
      findings: findings,
    );
  }

  static MediaItem _reported(
    MediaItem item,
    MediaProblem? problem,
    int? row,
    List<ValidationFinding> findings,
  ) {
    findings.add(
      ValidationFinding(
        code: problem == null ? FindingCode.w106 : FindingCode.w108,
        customMessage: problem == null ? '' : '${MediaException(problem)}',
        rowNumber: row,
        offendingValue: item.name,
      ),
    );
    return item;
  }

  Future<Map<String, MediaItem>> _installedMedia(String packUid) async {
    final rows =
        await (_db.selectOnly(_db.questions).join([
                innerJoin(
                  _db.packs,
                  _db.packs.id.equalsExp(_db.questions.packId),
                  useColumns: false,
                ),
              ])
              ..addColumns([_db.questions.mediaJson])
              ..where(
                _db.packs.packUid.equals(packUid) &
                    _db.questions.mediaJson.like('%"file"%'),
              ))
            .get();
    return {
      for (final row in rows)
        for (final m in MediaItem.decodeList(
          row.read(_db.questions.mediaJson)!,
        ))
          if (m.file != null) m.name: m,
    };
  }
}
