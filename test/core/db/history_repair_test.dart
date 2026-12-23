import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// Rows the old streak catch-up and goal bonus wrote (audit C-04, C-05, C-07)
/// are put right the first time the database is opened.
void main() {
  late Directory root;
  late File file;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('history_repair_test');
    file = File('${root.path}/qe.sqlite');
  });

  tearDown(() => root.delete(recursive: true));

  QeDatabase open() => QeDatabase.forTesting(NativeDatabase(file));

  Future<void> day(
    QeDatabase db,
    String key, {
    required int reviews,
    int? logged,
    bool met = false,
    bool frozen = false,
    int? streakAfter,
  }) async {
    await db
        .into(db.dailyStats)
        .insert(
          DailyStatsCompanion.insert(
            dateKey: key,
            reviewsDone: Value(reviews),
            goalMet: Value(met),
            freezeConsumed: Value(frozen),
            streakAfter: Value(streakAfter),
          ),
        );
    // Late at night, so on the next calendar date but the same logical day.
    final d = DateTime.parse(key);
    for (var i = 0; i < (logged ?? reviews); i++) {
      await db
          .into(db.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              questionId: 1,
              sessionId: 1,
              reviewedAt: DateTime(
                d.year,
                d.month,
                d.day + 1,
                1,
                i,
              ).millisecondsSinceEpoch,
              wasCorrect: true,
              grade: 'good',
              responseMs: 1,
              wasNew: false,
              reviewKind: 'review',
            ),
          );
    }
  }

  Future<void> meta(QeDatabase db, String key, String value) => db
      .into(db.appMeta)
      .insertOnConflictUpdate(AppMetaEntry(key: key, value: value));

  /// Writes a database as an older version left it, without the repair mark.
  Future<void> old(Future<void> Function(QeDatabase db) seed) async {
    final db = open();
    await seed(db);
    await (db.delete(
      db.appMeta,
    )..where((t) => t.key.equals('history_repair_v1'))).go();
    await db.close();
  }

  Future<Map<String, String>> days(QeDatabase db) async => {
    for (final d in await db.select(db.dailyStats).get())
      d.dateKey: '${d.reviewsDone} ${d.goalMet} ${d.freezeConsumed}',
  };

  Future<Map<String, String>> metas(QeDatabase db) async => {
    for (final m in await db.select(db.appMeta).get()) m.key: m.value,
  };

  test('completed days, review counts and the streak are restored', () async {
    await old((db) async {
      await day(
        db,
        '2026-11-08',
        reviews: 4,
        logged: 3,
        met: true,
        streakAfter: 5,
      );
      // The catch-up marked this completed day as missed and reset the streak.
      await day(db, '2026-11-09', reviews: 4, logged: 3, streakAfter: 6);
      await day(
        db,
        '2026-11-10',
        reviews: 4,
        logged: 3,
        met: true,
        streakAfter: 1,
      );
      await meta(db, 'last_open_date_key', '2026-11-10');
      await meta(db, 'streak_current', '1');
      await meta(db, 'streak_best', '6');
    });

    final db = open();
    expect(await days(db), {
      '2026-11-08': '3 true false',
      '2026-11-09': '3 true false',
      '2026-11-10': '3 true false',
    });
    final m = await metas(db);
    expect(m['streak_current'], '3');
    expect(m['streak_best'], '6');
    await db.close();
  });

  test('correct history stays as it is', () async {
    await old((db) async {
      await day(db, '2026-11-07', reviews: 3, met: true, streakAfter: 7);
      await day(db, '2026-11-08', reviews: 0, frozen: true);
      await day(db, '2026-11-09', reviews: 2);
      await day(db, '2026-11-10', reviews: 3, met: true, streakAfter: 1);
      await meta(db, 'last_open_date_key', '2026-11-10');
      await meta(db, 'streak_current', '1');
    });

    final db = open();
    expect(await days(db), {
      '2026-11-07': '3 true false',
      '2026-11-08': '0 false true',
      '2026-11-09': '2 false false',
      '2026-11-10': '3 true false',
    });
    expect((await metas(db))['streak_current'], '1');
    await db.close();
  });

  test('a longer stored streak is never lowered', () async {
    await old((db) async {
      await day(db, '2026-11-10', reviews: 3, met: true, streakAfter: 20);
      await meta(db, 'last_open_date_key', '2026-11-10');
      await meta(db, 'streak_current', '20');
    });

    final db = open();
    expect((await metas(db))['streak_current'], '20');
    await db.close();
  });

  test('it runs once', () async {
    await old((_) async {});
    var db = open();
    await day(db, '2026-11-10', reviews: 4, logged: 3, met: true);
    await db.close();

    db = open();
    expect(await days(db), {'2026-11-10': '4 true false'});
    await db.close();
  });
}
