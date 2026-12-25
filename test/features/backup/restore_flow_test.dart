import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

/// Audit F-15 (zip-slip) and F-16 (validate before swapping).
void main() {
  late Directory root;
  late Directory temp;
  late Directory docs;
  late File live;
  late QeDatabase current;
  late SharedPreferences prefs;
  const clock = SystemClock();

  setUp(() async {
    root = await Directory.systemTemp.createTemp('restore_test');
    temp = await Directory(p.join(root.path, 'tmp')).create();
    docs = await Directory(p.join(root.path, 'docs')).create();
    live = File(p.join(docs.path, qeDatabaseFileName));
    _sqliteFile(live.path, userVersion: 9, marker: 'live');
    current = QeDatabase.forTesting(
      DatabaseConnection(NativeDatabase.memory()),
    );
    SharedPreferences.setMockInitialValues({'daily_goal': 20});
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() async {
    await current.close();
    await root.delete(recursive: true);
  });

  Future<bool> restore(File backup) => RestoreFlow.executeRestore(
    backup,
    current,
    clock,
    tempDir: temp,
    appDocDir: docs,
    prefs: prefs,
  );

  File backupWith(Map<String, List<int>> entries) {
    final archive = Archive();
    entries.forEach((name, bytes) {
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    });
    final file = File(p.join(root.path, 'b_${entries.length}.qebackup'));
    file.writeAsBytesSync(ZipEncoder().encode(archive));
    return file;
  }

  List<int> manifest({int schema = 9}) =>
      utf8.encode(jsonEncode({'format': 1, 'schemaVersion': schema}));

  List<int> dbBytes({int userVersion = 9, String marker = 'restored'}) {
    final f = File(p.join(root.path, 'src_$marker.db'));
    _sqliteFile(f.path, userVersion: userVersion, marker: marker);
    return f.readAsBytesSync();
  }

  String liveMarker() {
    final db = sqlite3.open(live.path, mode: OpenMode.readOnly);
    try {
      return db.select('SELECT v FROM marker').single['v'] as String;
    } finally {
      db.dispose();
    }
  }

  test('a valid backup replaces the database and settings', () async {
    final ok = await restore(
      backupWith({
        'manifest.json': manifest(),
        'data.db': dbBytes(),
        'settings.json': utf8.encode(jsonEncode({'daily_goal': 35})),
      }),
    );
    expect(ok, isTrue);
    expect(liveMarker(), 'restored');
    expect(prefs.getInt('daily_goal'), 35);
  });

  test(
    'an entry that climbs out of the work folder is refused (F-15)',
    () async {
      final escaped = File(p.join(temp.path, 'evil.txt'));
      await expectLater(
        restore(
          backupWith({
            'manifest.json': manifest(),
            'data.db': dbBytes(),
            '../evil.txt': utf8.encode('x'),
          }),
        ),
        throwsA(isA<RestoreException>()),
      );
      expect(escaped.existsSync(), isFalse);
      expect(liveMarker(), 'live');
    },
  );

  test('a corrupt data.db is refused before the live database is touched '
      '(F-16)', () async {
    await expectLater(
      restore(
        backupWith({
          'manifest.json': manifest(),
          'data.db': utf8.encode('not a database at all, just text'),
        }),
      ),
      throwsA(isA<RestoreException>()),
    );
    expect(liveMarker(), 'live');
    // The live connection was not closed for a backup that was never usable.
    expect(
      await current.customSelect('SELECT 1 AS one').getSingle(),
      isNotNull,
    );
  });

  test(
    'a failure after the database was closed asks for a restart (G-05)',
    () async {
      final database = dbBytes();
      final good = {'manifest.json': manifest(), 'data.db': database};
      Future<bool> restoreInto(File backup, Directory folder) =>
          RestoreFlow.executeRestore(
            backup,
            current,
            clock,
            tempDir: temp,
            appDocDir: folder,
            prefs: prefs,
          );
      Matcher fails({required bool needsRestart}) => throwsA(
        isA<RestoreException>().having(
          (e) => e.needsRestart,
          'needsRestart',
          needsRestart,
        ),
      );

      await expectLater(
        restoreInto(backupWith({'data.db': database}), docs),
        fails(needsRestart: false),
      );
      await expectLater(
        restoreInto(backupWith(good), Directory(p.join(root.path, 'missing'))),
        fails(needsRestart: true),
      );
      expect(liveMarker(), 'live');
    },
  );

  test(
    'a database newer than the app is refused, whatever the manifest says',
    () async {
      await expectLater(
        restore(
          backupWith({
            'manifest.json': manifest(schema: 9),
            'data.db': dbBytes(userVersion: current.schemaVersion + 1),
          }),
        ),
        throwsA(isA<RestoreException>()),
      );
      expect(liveMarker(), 'live');
    },
  );

  test(
    'a stale write-ahead log is not replayed onto the restored database',
    () async {
      final wal = File('${live.path}-wal')..writeAsStringSync('stale');
      await restore(
        backupWith({'manifest.json': manifest(), 'data.db': dbBytes()}),
      );
      expect(wal.existsSync(), isFalse);
      expect(liveMarker(), 'restored');
    },
  );
}

void _sqliteFile(
  String path, {
  required int userVersion,
  required String marker,
}) {
  final db = sqlite3.open(path);
  try {
    db.execute('CREATE TABLE marker (v TEXT)');
    db.execute("INSERT INTO marker VALUES ('$marker')");
    db.execute('PRAGMA user_version = $userVersion');
  } finally {
    db.dispose();
  }
}
