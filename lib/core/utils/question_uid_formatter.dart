import 'package:qe_edu/core/utils/own_question.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

/// Turns a question id such as `c18q005` into "Chapter 18, Question 5" in the
/// learner's language, and says of the learner's own words that they are. Any
/// other id is returned as it is.
String formatQuestionUid(AppLocalizations l10n, String uid) {
  if (isOwnUid(uid)) return l10n.addedByYou;
  final match = RegExp(r'^[cC](\d+)[qQ](\d+)$').firstMatch(uid.trim());
  if (match == null) return uid;
  return l10n.chapterAndQuestion(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
  );
}
