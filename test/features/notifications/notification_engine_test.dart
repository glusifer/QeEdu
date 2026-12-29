import 'dart:convert';
import 'dart:ui';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/notifications/domain/notification_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' show TZDateTime;

import '../../support/study_db.dart';

/// Audit F-18: what gets scheduled, and with which content.

class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;
  @override
  DateTime now() => _now;
}

class _Scheduled {
  _Scheduled(
    this.id,
    this.title,
    this.body,
    this.when,
    this.channelName,
    this.repeats,
    this.mode,
  );
  final int id;
  final DateTime when;
  final String? title;
  final String? body;
  final String? channelName;
  final bool repeats;
  final AndroidScheduleMode mode;
}

class _Android implements AndroidFlutterLocalNotificationsPlugin {
  bool exactAllowed = false;

  @override
  Future<bool?> canScheduleExactNotifications() async => exactAllowed;

  @override
  Future<bool?> requestExactAlarmsPermission() async => exactAllowed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingPlugin implements FlutterLocalNotificationsPlugin {
  final scheduled = <_Scheduled>[];
  final android = _Android();

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() => android as T;

  /// The payload of the notification whose tap started the app.
  String? launchedBy;

  @override
  Future<bool?> initialize(
    InitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async => true;

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async => NotificationAppLaunchDetails(
    launchedBy != null,
    notificationResponse: NotificationResponse(
      notificationResponseType: NotificationResponseType.selectedNotification,
      payload: launchedBy,
    ),
  );

  /// Runs once, when the next notification is being scheduled.
  void Function()? onSchedule;

  @override
  Future<void> cancelAll() async => scheduled.clear();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #zonedSchedule) {
      final args = invocation.positionalArguments;
      final details = args[4] as NotificationDetails;
      scheduled.add(
        _Scheduled(
          args[0] as int,
          args[1] as String?,
          args[2] as String?,
          args[3] as DateTime,
          details.android?.channelName,
          invocation.namedArguments[#matchDateTimeComponents] != null,
          invocation.namedArguments[#androidScheduleMode]
              as AndroidScheduleMode,
        ),
      );
      onSchedule?.call();
      onSchedule = null;
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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

  NotificationEngine engine({Locale Function()? locale, DateTime? at}) =>
      NotificationEngine(
        plugin,
        settings,
        db,
        db.learningDao,
        _FixedClock(at ?? now),
        locale: locale,
      );

  test('switching off during a reschedule leaves nothing scheduled '
      '(G-15)', () async {
    final notifications = engine();
    late Future<void> second;
    plugin.onSchedule = () => second = settings
        .setNotificationsEnabled(false)
        .then((_) => notifications.scheduleAllEnabled());
    await notifications.scheduleAllEnabled();
    await second;
    expect(plugin.scheduled, isEmpty);
  });

  test('reminders are exact once the learner allows it, and inexact again '
      'when that is taken back', () async {
    final notifications = engine();
    Future<Set<AndroidScheduleMode>> modes() async {
      await notifications.scheduleAllEnabled();
      return {for (final s in plugin.scheduled) s.mode};
    }

    // Android refuses an exact alarm without the access.
    expect(await modes(), {AndroidScheduleMode.inexactAllowWhileIdle});
    expect(await notifications.askToBeOnTime(), isTrue);
    expect(await modes(), {AndroidScheduleMode.exactAllowWhileIdle});
    plugin.android.exactAllowed = false;
    expect(await modes(), {AndroidScheduleMode.inexactAllowWhileIdle});
  });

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

  test('no daily reminder while every pack is paused, on later days '
      'either', () async {
    await seedFresh(3);
    Iterable<int> daily() => [
      for (final s in plugin.scheduled)
        if (s.id == 1001 || (s.id > 1010 && s.id < 1020)) s.id,
    ];
    await db.packsDao.setPaused(1, true);
    await engine().scheduleAllEnabled();
    expect(daily(), isEmpty);
    await db.packsDao.setPaused(1, false);
    await engine().scheduleAllEnabled();
    expect(daily(), hasLength(7));
  });

  test('notification copy follows a Russian device locale (F-27)', () async {
    await seedFresh(1);
    await db
        .into(db.appMeta)
        .insert(const AppMetaEntry(key: 'streak_current', value: '5'));
    await engine(locale: () => const Locale('ru', 'RU')).scheduleAllEnabled();

    final daily = plugin.scheduled.where((s) => s.id == 1001).single;
    expect(daily.title, 'Готовы учиться?');
    expect(daily.body, 'Пора узнать что-то новое');
    expect(daily.channelName, 'Ежедневные напоминания');

    final streak = plugin.scheduled.where((s) => s.id == 1002).single;
    expect(streak.title, 'Серия под угрозой!');
    expect(
      streak.body,
      'День 5 вашей серии — осталось 20 повторений, чтобы её сохранить',
    );
  });

  test(
    'reminders keep the time of the device when its zone has no name',
    () async {
      // Nothing answers the zone question in a test. The hours were UTC's then.
      await seedFresh(1);
      await engine().scheduleAllEnabled();
      final daily = plugin.scheduled.where((s) => s.id == 1001).single;
      expect(
        daily.when.timeZoneOffset.inMinutes,
        DateTime.now().timeZoneOffset.inMinutes,
      );
    },
  );

  test('reminders follow the device to another time zone', () async {
    const channel = MethodChannel('flutter_timezone');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await seedFresh(1);
    final notifications = engine();

    for (final zone in ['Asia/Baku', 'America/New_York']) {
      messenger.setMockMethodCallHandler(channel, (_) async => zone);
      await notifications.scheduleAllEnabled();
      final daily = plugin.scheduled.where((s) => s.id == 1001).single;
      expect((daily.when as TZDateTime).location.name, zone);
    }
  });

  test('an unsupported device locale falls back to English', () async {
    await seedFresh(1);
    await engine(locale: () => const Locale('fr', 'FR')).scheduleAllEnabled();

    final daily = plugin.scheduled.where((s) => s.id == 1001).single;
    expect(daily.title, 'Ready to learn?');
    expect(daily.body, 'Time to learn something new');
    expect(daily.channelName, 'Daily Reminders');
  });

  test("tomorrow's reminder counts what is due tomorrow (O-09)", () async {
    await seedPack(
      db,
      chapters: {'T': 30},
      state: ReviewStatesCompanion(
        srsState: const Value('review'),
        dueAt: Value(dueFrom(now, 1)),
      ),
    );
    // Today's work is done and the reminder time has passed.
    await engine(at: DateTime(2026, 3, 10, 21)).scheduleAllEnabled();

    final next = plugin.scheduled.where((s) => s.id == 1001).single;
    expect((next.when.day, next.when.hour), (11, 19));
    expect(next.body, contains('30'));
  });

  group('streak at risk (C-18)', () {
    Future<_Scheduled?> alert(DateTime at, {required bool goalMet}) async {
      await db
          .into(db.appMeta)
          .insert(const AppMetaEntry(key: 'streak_current', value: '5'));
      await db
          .into(db.dailyStats)
          .insert(
            DailyStatsCompanion.insert(
              dateKey: '2026-03-10',
              reviewsDone: const Value(12),
              goalMet: Value(goalMet),
            ),
          );
      await engine(at: at).scheduleAllEnabled();
      return plugin.scheduled.where((s) => s.id == 1002).singleOrNull;
    }

    test('tonight while the goal is open', () async {
      final tonight = await alert(now, goalMet: false);
      expect(tonight!.when.day, 10);
      expect(tonight.body, contains('8 reviews'));
    });

    test('tomorrow once it is met, in case the app stays closed', () async {
      final tomorrow = await alert(now, goalMet: true);
      expect(tomorrow!.when.day, 11);
      expect(tomorrow.body, contains('20 reviews'));
    });

    test('not at all when tonight was missed', () async {
      expect(await alert(DateTime(2026, 3, 11, 1), goalMet: false), isNull);
    });
  });

  test('a tap that starts the app opens its link, once (C-19)', () async {
    NotificationEngine.resetLaunchHandled();
    plugin.launchedBy = 'qeedu://session/daily';
    final opened = <String>[];
    Future<void> open(String link) async => opened.add(link);

    await engine().init(open);
    expect(opened, ['qeedu://session/daily']);
    // The app restarts itself after a restore; the details stay the same.
    await engine().init(open);
    expect(opened, hasLength(1));
  });
}
