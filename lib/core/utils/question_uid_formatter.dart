/// Converts a raw [questionUid] into a human-readable label.
///
/// Pattern: `c{chapter}q{question}` (case-insensitive, leading zeros stripped).
/// Examples:
///   `c18q005` → `Chapter 18, Question 5`
///   `c1q001`  → `Chapter 1, Question 1`
///   `C18Q005` → `Chapter 18, Question 5`
///   `q0001`   → `q0001`  (no match — returned as-is)
String formatQuestionUid(String uid) {
  final match = RegExp(r'^[cC](\d+)[qQ](\d+)$').firstMatch(uid.trim());
  if (match == null) return uid;
  final chapter = int.parse(match.group(1)!);
  final question = int.parse(match.group(2)!);
  return 'Chapter $chapter, Question $question';
}
