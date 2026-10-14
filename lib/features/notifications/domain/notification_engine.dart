import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:qe_edu/core/db/daos/learning_dao.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/date_utils.dart';
import 'package:qe_edu/features/notifications/domain/notification_planner.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationEngine {
  final FlutterLocalNotificationsPlugin _plugin;
  final SettingsService _settings;
  final QeDatabase _db;
  final LearningDao _learningDao;
  final Clock clock;

  NotificationEngine(
    this._plugin,
    this._settings,
    this._db,
    this._learningDao,
    this.clock,
  );

  static Future<void>? _timezonesReady;

  /// Loads the time-zone database and the device zone, once. Scheduling
  /// awaits it, so a schedule made right after launch can't run before the
  /// zone is known (audit F-18).
  static Future<void> initializeTimezones() =>
      _timezonesReady ??= _initializeTimezones();

  static Future<void> _initializeTimezones() async {
    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      // Fallback to UTC if timezone detection fails
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> init(Future<void> Function(String payload) onDeepLink) async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        if (details.payload != null) {
          await onDeepLink(details.payload!);
        }
      },
    );
  }

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final plugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final result = await plugin?.requestNotificationsPermission();
      return result ?? false;
    }
    return false;
  }

  Future<void> scheduleAllEnabled() async {
    await initializeTimezones();
    await _plugin.cancelAll();

    if (!_settings.notificationsEnabled) return;

    // N-1 Daily Reminder
    await _scheduleDailyReminder();

    // N-2 Streak At Risk
    if (_settings.streakAtRiskEnabled) {
      await _scheduleStreakAtRisk();
    }

    // N-3 Weekly Summary
    if (_settings.weeklySummaryEnabled) {
      await _scheduleWeeklySummary();
    }
  }

  Future<void> _scheduleDailyReminder() async {
    final nowMs = clock.now().millisecondsSinceEpoch;

    final dueLearning = await _learningDao.getDueLearningCards(nowMs, 500);
    final dueReview = await _learningDao.getDueReviewCards(nowMs, 500);
    final dueCount = dueLearning.length + dueReview.length;

    final startOfTodayMs = clock
        .now()
        .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)
        .millisecondsSinceEpoch;
    final newSeenToday = await _learningDao.getNewSeenToday(startOfTodayMs);
    final remainingNew = _settings.dailyNewLimit - newSeenToday;

    final newAvailable = remainingNew > 0
        ? await _learningDao.getNewCards(remainingNew)
        : <Question>[];

    final weakCount = await _db
        .customSelect(
          'SELECT COUNT(*) FROM questions WHERE id IN (SELECT question_id FROM review_states WHERE is_weak = 1 AND due_at <= $nowMs)',
        )
        .get()
        .then((v) => v.first.read<int>('COUNT(*)'));

    final content = NotificationPlanner.dailyReminder(
      dueCount: dueCount,
      newAvailableCount: newAvailable.length,
      weakDueCount: weakCount,
    );

    // Parse time setting (e.g. "19:00")
    final timeParts = _settings.notificationTime.split(':');
    final hour = int.tryParse(timeParts[0]) ?? 19;
    final minute = int.tryParse(timeParts.elementAtOrNull(1) ?? '') ?? 0;
    final first = _nextInstanceOfTime(hour, minute);

    // The counts are only true for the next reminder, so it fires once
    // (suppressed when nothing is due, §15.2). The following days, in case
    // the app isn't opened to reschedule, get copy that can't go stale.
    if (content != null) {
      await _scheduleDaily(1001, content, first);
    }
    for (var day = 1; day <= 6; day++) {
      await _scheduleDaily(
        1010 + day,
        NotificationPlanner.dailyReminderGeneric(),
        first.add(Duration(days: day)),
      );
    }
  }

  Future<void> _scheduleDaily(
    int id,
    NotificationContent content,
    tz.TZDateTime when,
  ) => _plugin.zonedSchedule(
    id,
    content.title,
    content.body,
    when,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminders',
        'Daily Reminders',
        channelDescription: 'Daily study reminders',
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: 'qeedu://session/daily',
  );

  Future<void> _scheduleStreakAtRisk() async {
    final currentStreakRow = await (_db.select(
      _db.appMeta,
    )..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
    final int currentStreak = int.tryParse(currentStreakRow?.value ?? '0') ?? 0;

    final todayKey = dateKey(clock.now());
    final stat = await (_db.select(
      _db.dailyStats,
    )..where((t) => t.dateKey.equals(todayKey))).getSingleOrNull();

    final content = NotificationPlanner.streakAtRisk(
      currentStreak: currentStreak,
      goalMetToday: stat?.goalMet ?? false,
      reviewsDoneToday: stat?.reviewsDone ?? 0,
      dailyGoal: _settings.dailyGoal,
    );

    if (content == null) return;

    final scheduleTime = _nextInstanceOfTime(21, 30);

    await _plugin.zonedSchedule(
      1002,
      content.title,
      content.body,
      scheduleTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_alerts',
          'Streak Alerts',
          channelDescription: 'Alerts to protect your streak',
        ),
      ),
      // Today only: tomorrow the streak or the goal may have changed.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'qeedu://session/daily',
    );
  }

  Future<void> _scheduleWeeklySummary() async {
    // Sun 18:00
    final scheduleTime = _nextInstanceOfSundayTime(18, 0);
    final content = NotificationPlanner.weeklySummary();

    await _plugin.zonedSchedule(
      1003,
      content.title,
      content.body,
      scheduleTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_summary',
          'Weekly Summary',
          channelDescription: 'Weekly progress summary',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'qeedu://stats',
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.from(clock.now(), tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfSundayTime(int hour, int minute) {
    tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);
    while (scheduledDate.weekday != DateTime.sunday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
