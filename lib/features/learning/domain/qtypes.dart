/// Question-type string constants as stored in `questions.qtype`
/// (QE-CSV/1 `type` column, plan §12.5). Single source — never compare
/// against raw string literals elsewhere.
abstract final class QTypes {
  static const String single = 'single';
  static const String multi = 'multi';
  static const String truefalse = 'truefalse';
}
