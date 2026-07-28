import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/utils/question_uid_formatter.dart';

void main() {
  group('formatQuestionUid', () {
    test('standard c18q005 → Chapter 18, Question 5', () {
      expect(formatQuestionUid('c18q005'), 'Chapter 18, Question 5');
    });

    test('c1q001 → Chapter 1, Question 1 (strips leading zeros)', () {
      expect(formatQuestionUid('c1q001'), 'Chapter 1, Question 1');
    });

    test('c2q10 → Chapter 2, Question 10', () {
      expect(formatQuestionUid('c2q10'), 'Chapter 2, Question 10');
    });

    test('uppercase C18Q005 → Chapter 18, Question 5 (case-insensitive)', () {
      expect(formatQuestionUid('C18Q005'), 'Chapter 18, Question 5');
    });

    test('q0001 → q0001 (no chapter prefix, returned as-is)', () {
      expect(formatQuestionUid('q0001'), 'q0001');
    });

    test('empty string → empty string (fallback)', () {
      expect(formatQuestionUid(''), '');
    });

    test('arbitrary string → returned as-is', () {
      expect(formatQuestionUid('SOME-CUSTOM-ID'), 'SOME-CUSTOM-ID');
    });

    test('leading/trailing whitespace is trimmed before matching', () {
      expect(formatQuestionUid('  c18q005  '), 'Chapter 18, Question 5');
    });

    test('c100q999 → Chapter 100, Question 999 (large numbers)', () {
      expect(formatQuestionUid('c100q999'), 'Chapter 100, Question 999');
    });
  });
}
