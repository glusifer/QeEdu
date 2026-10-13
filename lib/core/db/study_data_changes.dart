import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// Emits whenever study data is written (answers, schedules, daily stats,
/// XP/streak meta, sessions, packs). Dashboards listen to it and reload, so
/// they reflect a session as soon as it's saved (audit F-06).
final studyDataChangesProvider = StreamProvider<void>((ref) {
  final db = ref.watch(dbProvider);
  return db.tableUpdates(
    TableUpdateQuery.onAllTables([
      db.reviewLog,
      db.reviewStates,
      db.dailyStats,
      db.appMeta,
      db.sessions,
      db.packs,
      db.questions,
    ]),
  );
});
