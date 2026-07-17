import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'daos/packs_dao.dart';
import 'daos/questions_dao.dart';
import 'daos/sessions_dao.dart';
import 'daos/learning_dao.dart';
import 'tables.dart';

part 'qe_database.g.dart';

@DriftDatabase(
  tables: [
    Packs,
    Topics,
    Questions,
    ReviewStates,
    Sessions,
    ReviewLog,
    DailyStats,
    Achievements,
    AppMeta,
  ],
  daos: [
    PacksDao,
    QuestionsDao,
    SessionsDao,
    LearningDao,
  ],
)
class QeDatabase extends _$QeDatabase {
  QeDatabase() : super(_openConnection());
  QeDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON;');
        await customStatement('PRAGMA journal_mode=WAL;');
      },
    );
  }
}

final dbProvider = Provider<QeDatabase>((ref) {
  final db = QeDatabase();
  ref.onDispose(db.close);
  return db;
});

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'qe_edu.sqlite'));

    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }

    final cachebase = (await getTemporaryDirectory()).path;
    sqlite3.tempDirectory = cachebase;

    return NativeDatabase.createInBackground(file);
  });
}
