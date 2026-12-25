import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';
import 'package:qe_edu/features/import/domain/validation_finding.dart';

void main() {
  group('PackCsvParser', () {
    test('valid_template parses with zero findings', () async {
      final file = File('test/fixtures/csv/valid_template.csv');
      final content = await file.readAsString();
      final parser = PackCsvParser();
      final pack = await parser.parseString(content);

      expect(pack.findings, isEmpty);
      expect(pack.metadata!.packId, 'cswip31-welding-inspection');
      expect(pack.questions.length, 3);

      final q1 = pack.questions[0];
      expect(q1.id, 'q0001');
      expect(q1.type, 'single');
      expect(q1.options.length, 4);
      expect(q1.correctIndices, [0]);

      final q2 = pack.questions[1];
      expect(q2.id, 'q0002');
      expect(q2.type, 'multi');
      expect(q2.options.length, 4);
      expect(q2.correctIndices, [0, 2]);

      final q3 = pack.questions[2];
      expect(q3.type, 'truefalse');
      expect(q3.options, ['True', 'False']);
      expect(q3.correctIndices, [0]);
    });

    test('E-001 missing schema', () async {
      const csv = '''# pack_id: test
# title: Test
# version: 1
# language: en
id,type,question,option_a,option_b,correct
q1,single,Q,A,B,A
''';
      final parser = PackCsvParser();
      final pack = await parser.parseString(csv);
      expect(pack.hasErrors, isTrue);
      expect(pack.findings.any((f) => f.code == FindingCode.e001), isTrue);
    });

    test('E-011 duplicate ID', () async {
      const csv = '''# schema: qe-csv/1
# pack_id: test
# title: Test
# version: 1
# language: en
id,type,question,option_a,option_b,correct
q1,single,Q,A,B,A
q1,single,Q2,C,D,A
''';
      final parser = PackCsvParser();
      final pack = await parser.parseString(csv);
      expect(pack.hasErrors, isTrue);
      expect(pack.findings.any((f) => f.code == FindingCode.e011), isTrue);
    });

    test('qe-csv/2 parses overview and chapter metadata', () async {
      const csv = '''# schema: qe-csv/2
# pack_id: test
# title: Test
# version: 1
# language: en
# overview: This is a book overview
id,type,question,option_a,option_b,correct,topic,chapter_summary,chapter_key_points,chapter_why
q1,single,Q,A,B,A,Ch1,Summary 1,Point 1,Why 1
q2,single,Q,A,B,A,Ch1,,,
q3,single,Q,A,B,A,Ch2,Summary 2,Point 2,Why 2
''';
      final parser = PackCsvParser();
      final pack = await parser.parseString(csv);
      expect(pack.hasErrors, isFalse);
      expect(pack.metadata!.overview, 'This is a book overview');

      expect(pack.chapterIntros.length, 2);
      expect(pack.chapterIntros['Ch1']!.summary, 'Summary 1');
      expect(pack.chapterIntros['Ch1']!.keyPoints, 'Point 1');
      expect(pack.chapterIntros['Ch1']!.whyEssential, 'Why 1');

      expect(pack.chapterIntros['Ch2']!.summary, 'Summary 2');
    });

    test('W-210 conflicting chapter intro', () async {
      const csv = '''# schema: qe-csv/2
# pack_id: test
# title: Test
# version: 1
# language: en
id,type,question,option_a,option_b,correct,topic,chapter_summary,chapter_key_points,chapter_why
q1,single,Q,A,B,A,Ch1,Summary 1,Point 1,Why 1
q2,single,Q,A,B,A,Ch1,Summary Diff,,
''';
      final parser = PackCsvParser();
      final pack = await parser.parseString(csv);
      expect(pack.hasErrors, isFalse);
      expect(pack.findings.any((f) => f.code == FindingCode.w210), isTrue);
      // first wins
      expect(pack.chapterIntros['Ch1']!.summary, 'Summary 1');
    });

    test('W-211 overview present in qe-csv/1', () async {
      const csv = '''# schema: qe-csv/1
# pack_id: test
# title: Test
# version: 1
# language: en
# overview: Will be ignored
id,type,question,option_a,option_b,correct,topic
q1,single,Q,A,B,A,Ch1
''';
      final parser = PackCsvParser();
      final pack = await parser.parseString(csv);
      expect(pack.hasErrors, isFalse);
      expect(pack.findings.any((f) => f.code == FindingCode.w211), isTrue);
      expect(pack.metadata!.overview, '');
    });

    // We can add the 2k rows test in the same file to measure performance.
    test('2k-row fixture parses < 1 s', () async {
      final sb = StringBuffer('''# schema: qe-csv/1
# pack_id: test
# title: Test
# version: 1
# language: en
id,type,question,option_a,option_b,correct
''');
      for (int i = 0; i < 2000; i++) {
        sb.writeln('q$i,single,Question $i,A,B,A');
      }
      final stopwatch = Stopwatch()..start();
      final parser = PackCsvParser();
      final pack = await parser.parseString(sb.toString());
      stopwatch.stop();

      if (pack.hasErrors) {
        debugPrint('Errors: ${pack.findings}');
      }
      expect(pack.hasErrors, isFalse);
      expect(pack.questions.length, 2000);
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
    });

    test('takes 50,000 questions with warnings, not one more '
        '(N-01, C-32)', () async {
      // No type and no explanation are a warning each.
      String csv(int questions) {
        final sb = StringBuffer(
          '# schema: qe-csv/1\n# pack_id: test\n# title: Test\n'
          '# version: 1\n# language: en\n'
          'id,type,question,option_a,option_b,correct\n',
        );
        for (var i = 0; i < questions; i++) {
          sb.writeln('q$i,,Q,A,B,A');
        }
        return sb.toString();
      }

      final pack = await PackCsvParser().parseString(csv(50000));
      expect(pack.hasErrors, isFalse);
      expect(pack.questions, hasLength(50000));
      expect(pack.findings, hasLength(100000));

      final tooMany = await PackCsvParser().parseString(csv(50001));
      expect(tooMany.findings.single.code, FindingCode.e021);
    });
  });
}
