import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_service.dart';
import 'package:qe_edu/features/learning/data/learning_dao.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationEngine {
  final FlutterLocalNotificationsPlugin _plugin;
  final SettingsService _settings;
  final QeDatabase _db;
  final LearningDao _learningDao;

  NotificationEngine(this._plugin, this._settings, this._db, this._learningDao);

  static Future<void> initializeTimezones() async {
    tz.initializeTimeZones();
    try {
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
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
      final plugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final result = await plugin?.requestNotificationsPermission();
      return result ?? false;
    }
    return false;
  }

  Future<void> scheduleAllEnabled() async {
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
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    
    final dueLearning = await _learningDao.getDueLearningCards(nowMs, 500);
    final dueReview = await _learningDao.getDueReviewCards(nowMs, 500);
    final dueCount = dueLearning.length + dueReview.length;
    
    final startOfTodayMs = DateTime.now().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0).millisecondsSinceEpoch;
    final newSeenToday = await _learningDao.getNewSeenToday(startOfTodayMs);
    final remainingNew = 10 - newSeenToday; // Assuming config.dailyNewLimit is 10 for simplicity
    
    final newAvailable = remainingNew > 0 ? await _learningDao.getNewCards(remainingNew) : [];

    if (dueCount == 0 && newAvailable.isEmpty) {
      // Suppressed
      return;
    }

    String title = 'Ready to learn?';
    String body = '';

    if (dueCount > 0) {
      int estMin = (dueCount * 20 / 60).ceil();
      body = '$dueCount questions ready · ~$estMin min';
      
      // Weak nudge
      final weakCount = await _db.customSelect('SELECT COUNT(*) FROM questions WHERE id IN (SELECT question_id FROM review_states WHERE is_weak = 1 AND due_at <= $nowMs)').get().then((v) => v.first.read<int>('COUNT(*)'));
      if (weakCount >= 10) {
        body += ' (including $weakCount weak)';
      }
    } else {
      body = 'Time to learn something new';
    }

    // Parse time setting (e.g. "19:00")
    final timeParts = _settings.notificationTime.split(':');
    final hour = int.tryParse(timeParts[0]) ?? 19;
    final minute = int.tryParse(timeParts[1]) ?? 0;

    var scheduleTime = _nextInstanceOfTime(hour, minute);

    await _plugin.zonedSchedule(
      1001,
      title,
      body,
      scheduleTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminders',
          'Daily Reminders',
          channelDescription: 'Daily study reminders',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'qeedu://session/daily',
    );
  }

  Future<void> _scheduleStreakAtRisk() async {
    final currentStreakRow = await (_db.select(_db.appMeta)..where((t) => t.key.equals('streak_current'))).getSingleOrNull();
    int currentStreak = int.tryParse(currentStreakRow?.value ?? '0') ?? 0;

    if (currentStreak < 3) return;

    final todayKey = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
    final stat = await (_db.select(_db.dailyStats)..where((t) => t.dateKey.equals(todayKey))).getSingleOrNull();

    if (stat != null && stat.goalMet) return; // Goal already met today

    int reviewsDone = stat?.reviewsDone ?? 0;
    int goal = _settings.dailyGoal;
    int remaining = goal > reviewsDone ? goal - reviewsDone : 0;
    
    // We can't perfectly predict "app not opened since 21:00" natively just using flutter_local_notifications without background execution, 
    // but we schedule it for 21:30. The app cancels/reschedules on open.
    var scheduleTime = _nextInstanceOfTime(21, 30);

    await _plugin.zonedSchedule(
      1002,
      'Streak at risk!',
      'Day $currentStreak of your streak — $remaining reviews to keep it',
      scheduleTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_alerts',
          'Streak Alerts',
          channelDescription: 'Alerts to protect your streak',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'qeedu://session/daily',
    );
  }

  Future<void> _scheduleWeeklySummary() async {
    // Sun 18:00
    var scheduleTime = _nextInstanceOfSundayTime(18, 0);

    // Simplistic snapshot. Real accuracy might differ by Sunday, but local notifications are static at schedule time.
    await _plugin.zonedSchedule(
      1003,
      'Weekly Summary',
      'Check out how you did this week!',
      scheduleTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_summary',
          'Weekly Summary',
          channelDescription: 'Weekly progress summary',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'qeedu://stats',
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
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
