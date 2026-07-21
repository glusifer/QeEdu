/// Question-type string constants as stored in `questions.qtype`
/// (QE-CSV/1 `type` column, plan §12.5). Single source — never compare
/// against raw string literals elsewhere.
abstract final class QTypes {
  static const String single = 'single';
  static const String multi = 'multi';
  static const String truefalse = 'truefalse';
}

/// Review-kind string constants as stored in `review_log.review_kind`
/// (plan §11.4.6 / §13.13).
abstract final class ReviewKinds {
  static const String scheduled = 'scheduled';
  static const String learning = 'learning';
  static const String extra = 'extra';
}
