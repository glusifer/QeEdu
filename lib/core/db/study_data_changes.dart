import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// How many sessions are on screen. While there is one, it covers every
/// dashboard, so [studyDataChangesProvider] waits.
final sessionsOnScreenProvider = Provider<ValueNotifier<int>>((ref) {
  final count = ValueNotifier(0);
  ref.onDispose(count.dispose);
  return count;
});

/// Writes this close together count as one change: an answer alone writes
/// to five tables.
const studyDataChangesDelay = Duration(milliseconds: 100);

/// Emits after study data was written (answers, schedules, daily stats,
/// XP/streak meta, sessions, packs). Dashboards listen to it and reload, so
/// they reflect a session as soon as it's left (audit F-06).
///
/// A reload reads the whole study history, so it must not run for every
/// write, nor behind a session for screens nobody sees (audit C-27).
final studyDataChangesProvider = StreamProvider<void>((ref) {
  final db = ref.watch(dbProvider);
  final sessions = ref.watch(sessionsOnScreenProvider);
  final changes = StreamController<void>();
  Timer? soon;
  var waiting = false;

  void emitSoon() {
    soon?.cancel();
    soon = null;
    if (!waiting || sessions.value > 0) return;
    soon = Timer(studyDataChangesDelay, () {
      waiting = false;
      changes.add(null);
    });
  }

  final writes = db
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          db.reviewLog,
          db.reviewStates,
          db.dailyStats,
          db.appMeta,
          db.sessions,
          db.packs,
          db.questions,
        ]),
      )
      .listen((_) {
        waiting = true;
        emitSoon();
      });
  sessions.addListener(emitSoon);
  ref.onDispose(() {
    soon?.cancel();
    sessions.removeListener(emitSoon);
    unawaited(writes.cancel());
    unawaited(changes.close());
  });
  return changes.stream;
});
