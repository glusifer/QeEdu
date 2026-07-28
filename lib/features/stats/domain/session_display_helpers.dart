/// Maps raw session mode strings to human-readable labels.
String modeLabel(String mode) {
  switch (mode) {
    case 'daily':
      return 'Daily Review';
    case 'custom':
      return 'Practice';
    case 'weak':
      return 'Weak Focus';
    case 'new':
      return 'New Cards';
    case 'chapter':
      return 'Chapter';
    default:
      return mode;
  }
}

/// Formats a duration in milliseconds to "Xm Ys", "Xs", or "—" if null/zero.
String formatDuration(int? ms) {
  if (ms == null || ms <= 0) return '—';
  final total = Duration(milliseconds: ms);
  final m = total.inMinutes;
  final s = total.inSeconds % 60;
  if (m == 0) return '${s}s';
  return '${m}m ${s}s';
}
