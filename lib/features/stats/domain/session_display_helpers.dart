import 'package:qe_edu/l10n/app_localizations.dart';

/// Maps raw session mode strings to localized labels.
String modeLabel(AppLocalizations l10n, String mode) {
  switch (mode) {
    case 'daily':
      return l10n.sessionModeDaily;
    case 'custom':
      return l10n.practice;
    case 'weak':
      return l10n.sessionModeWeak;
    case 'new':
      return l10n.sessionModeNew;
    case 'collection':
      return l10n.sessionModeCollection;
    case 'chapter':
      return l10n.sessionModeChapter;
    default:
      return mode;
  }
}

/// Formats a duration in milliseconds as localized "Xm Ys" / "Xs", or "—" if
/// null/zero.
String formatDuration(AppLocalizations l10n, int? ms) {
  if (ms == null || ms <= 0) return '—';
  final total = Duration(milliseconds: ms);
  final m = total.inMinutes;
  final s = total.inSeconds % 60;
  if (m == 0) return l10n.durationSecondsShort(s);
  return l10n.durationMinutesSecondsShort(m, s);
}
