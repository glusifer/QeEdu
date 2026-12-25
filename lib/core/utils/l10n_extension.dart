import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

extension L10nExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// "25 Dec", in the learner's language and order.
  String shortDate(DateTime date) =>
      DateFormat.MMMd(l10n.localeName).format(date);

  /// "25 Dec 2026", in the learner's language and order.
  String mediumDate(DateTime date) =>
      DateFormat.yMMMd(l10n.localeName).format(date);

  /// [mediumDate] with the time.
  String dateAndTime(DateTime date) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(date);
}
