import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Audit F-18: what gets scheduled, and with which content.

class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;
  @override
  DateTime now() => _now;
}

class _Scheduled {
  _Scheduled(this.id, this.body, this.repeats);
  final int id;
  final String? body;
  final bool repeats;
}

class _RecordingPlugin implements FlutterLocalNotificationsPlugin {
  final scheduled = <_Scheduled>[];

  @override
  Future<void> cancelAll() async => scheduled.clear();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #zonedSchedule) {
      final args = invocation.positionalArguments;
      scheduled.add(
        _Scheduled(
          args[0] as int,
          args[2] as String?,
          invocation.namedArguments[#matchDateTimeComponents] != null,
        ),
      );
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  late QeDatabase db;
  late SettingsService settings;
  late _RecordingPlugin plugin;
  final now = DateTime(2026, 3, 10, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsService(await SharedPreferences.getInstance());
    await settings.setNotificationsEnabled(true);
    db = QeDatabase.forTesting(DatabaseConnection(NativeDatabase.memory()));
    plugin = _RecordingPlugin();
  });

  tearDown(() => db.close());

  NotificationEngine engine() => NotificationEngine(
    plugin,
    settings,
    db,
    db.learningDao,
    _FixedClock(now),
  );

  Future<void> seedFresh(int count) async {
    final packId = await db
        .into(db.packs)
        .insert(
          PacksCompanion.insert(
            packUid: 'p',
            title: 'P',
            schemaVersion: 1,
            questionCount: count,
            importedAt: 0,
            updatedAt: 0,
          ),
        );
    final topicId = await db
        .into(db.topics)
        .insert(
          TopicsCompanion.insert(packId: packId, name: 'T', sortOrder: 0),
        );
    for (var i = 1; i <= count; i++) {
      await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              id: Value(i),
              packId: packId,
              topicId: topicId,
              questionUid: 'q_$i',
              contentHash: 'h_$i',
              qtype: 'single',
              stem: 'Q$i',
              optionsJson: jsonEncode(['A', 'B']),
              correctJson: jsonEncode([0]),
            ),
          );
      await db
          .into(db.reviewStates)
          .insert(
            ReviewStatesCompanion.insert(
              questionId: Value(i),
              srsState: 'fresh',
            ),
          );
    }
  }

  test('scheduling waits for the time zone instead of failing on a cold '
      'start', () async {
    // NotificationEngine.initializeTimezones() is deliberately not called.
    await seedFresh(1);
    await engine().scheduleAllEnabled();
    expect(plugin.scheduled, isNotEmpty);
  });

  test('the daily reminder with today\'s counts fires once; later days get '
      'copy that cannot go stale', () async {
    await seedFresh(3);
    await engine().scheduleAllEnabled();

    final daily = plugin.scheduled.where((s) => s.id == 1001).single;
    expect(daily.repeats, isFalse);
    final later = plugin.scheduled.where((s) => s.id > 1010 && s.id < 1020);
    expect(later, hasLength(6));
    for (final s in later) {
      expect(s.body, isNot(matches(RegExp(r'\d'))));
    }
  });

  test('streak-at-risk is scheduled for today only', () async {
    await seedFresh(1);
    await db
        .into(db.appMeta)
        .insert(const AppMetaEntry(key: 'streak_current', value: '5'));
    await engine().scheduleAllEnabled();

    final streak = plugin.scheduled.where((s) => s.id == 1002).single;
    expect(streak.repeats, isFalse);
  });

  test('new cards count against the daily new limit setting, not a '
      'hard-coded 10', () async {
    await seedFresh(20);
    await settings.setDailyNewLimit(0);
    await engine().scheduleAllEnabled();
    // Nothing due and no new cards allowed today: the reminder is suppressed.
    expect(plugin.scheduled.where((s) => s.id == 1001), isEmpty);
  });
}
