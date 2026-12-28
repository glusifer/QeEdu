/// Utility functions for date manipulation according to qeEdu requirements.
library;

/// Computes the logical start of the day, which begins at 04:00 AM local time.
DateTime logicalDayStart(DateTime now) {
  if (now.hour < 4) {
    return DateTime(now.year, now.month, now.day - 1, 4, 0, 0);
  } else {
    return DateTime(now.year, now.month, now.day, 4, 0, 0);
  }
}

/// Computes the logical end of the day, which is 03:59:59.999 AM the following day.
DateTime logicalDayEnd(DateTime now) {
  final start = logicalDayStart(now);
  return DateTime(start.year, start.month, start.day + 1, 3, 59, 59, 999);
}

/// Computes the date key for a given local date based on the logical day (starts 04:00 AM).
/// Typically used to track daily goals and intake limits per local timezone.
String dateKey(DateTime localDate) =>
    calendarDateKey(logicalDayStart(localDate));

/// The `yyyy-MM-dd` key of [date]'s own calendar date. Use it for a date that
/// already names a logical day (such as a parsed key): [dateKey] would read
/// its midnight as the day before.
String calendarDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Computes the `due_at` timestamp in milliseconds for an item.
/// [day] is the current local time.
/// [n] is the interval in days.
/// According to §13.6.3:
/// `dueFrom(day, n)` = logical start of day + n days at 04:00 local.
int dueFrom(DateTime day, int n) {
  final start = logicalDayStart(day);
  final targetLocal = DateTime(start.year, start.month, start.day + n, 4, 0, 0);
  return targetLocal.millisecondsSinceEpoch;
}

/// The ISO 8601 week of [date], such as `2026-W01`. A week belongs to the
/// year its Thursday is in, so the last days of December can be in week 1.
String isoWeekKey(DateTime date) {
  // UTC, so a clock change can't shorten the difference.
  final thursday = DateTime.utc(
    date.year,
    date.month,
    date.day + DateTime.thursday - date.weekday,
  );
  final dayOfYear = thursday.difference(DateTime.utc(thursday.year)).inDays;
  final week = (dayOfYear ~/ 7 + 1).toString().padLeft(2, '0');
  return '${thursday.year}-W$week';
}
