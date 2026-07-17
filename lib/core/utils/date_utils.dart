/// Utility functions for date manipulation according to qeEdu requirements.

/// Computes the date key for a given local date.
/// Typically used to track daily goals and intake limits per local timezone.
String dateKey(DateTime localDate) {
  final year = localDate.year.toString().padLeft(4, '0');
  final month = localDate.month.toString().padLeft(2, '0');
  final day = localDate.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Computes the `due_at` timestamp in UTC milliseconds for an item.
/// [day] is the current local time.
/// [n] is the interval in days.
/// According to §13.6.3:
/// `dueFrom(day, n)` = local `day + n days` at 04:00 local, converted to UTC ms.
int dueFrom(DateTime day, int n) {
  final targetLocal = DateTime(day.year, day.month, day.day + n, 4, 0, 0);
  return targetLocal.toUtc().millisecondsSinceEpoch;
}
