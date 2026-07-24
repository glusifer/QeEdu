import 'dart:io';

void main(List<String> args) async {
  int size = 50000;
  String output = '50k_pack.csv';

  for (int i = 0; i < args.length; i++) {
    if (args[i] == '--size' && i + 1 < args.length) {
      size = int.tryParse(args[i + 1]) ?? 50000;
    } else if (args[i] == '--output' && i + 1 < args.length) {
      output = args[i + 1];
    }
  }

  final file = File(output);
  final sink = file.openWrite();

  sink.writeln('# schema: qe-csv/1');
  sink.writeln('# pack_id: perf-50k');
  sink.writeln('# title: Performance 50k Corpus');
  sink.writeln('# version: 1');
  sink.writeln('# language: en');
  sink.writeln('# author: QA Generator');
  sink.writeln(
    '# description: 50,000 auto-generated questions for performance testing.',
  );
  sink.writeln(
    'id,type,question,option_a,option_b,option_c,option_d,option_e,option_f,correct,explanation,topic,subtopic,difficulty,tags,reference,image,audio,video',
  );

  for (int i = 1; i <= size; i++) {
    final id = 'q${i.toString().padLeft(6, '0')}';
    final topic = 'Topic ${(i % 20) + 1}'; // 20 topics
    final subtopic = 'Subtopic ${(i % 100) + 1}'; // 100 subtopics

    // Mix types: 80% single, 10% multi, 10% truefalse
    String type;
    String question;
    String optA, optB, optC, optD, optE, optF;
    String correct;

    final r = i % 10;
    if (r == 8) {
      type = 'multi';
      question = 'Which of the following are properties of QA test $i?';
      optA = 'Property Alpha';
      optB = 'Property Beta';
      optC = 'Property Gamma';
      optD = 'Property Delta';
      optE = '';
      optF = '';
      correct = 'A; C'; // A and C
    } else if (r == 9) {
      type = 'truefalse';
      question = 'Is it true that QA test $i is valid?';
      optA = '';
      optB = '';
      optC = '';
      optD = '';
      optE = '';
      optF = '';
      correct = (i % 2 == 0) ? 'A' : 'B';
    } else {
      type = 'single';
      question = 'What is the primary feature of QA test $i?';
      optA = 'Feature 1 for test $i';
      optB = 'Feature 2 for test $i';
      optC = 'Feature 3 for test $i';
      optD = 'Feature 4 for test $i';
      optE = '';
      optF = '';
      final correctOpt = String.fromCharCode('A'.codeUnitAt(0) + (i % 4));
      correct = correctOpt;
    }

    final explanation =
        'Explanation for question $i. This provides context on why $correct is the right answer.';
    final tags = 'qa;test${i % 10}';
    final difficulty = (i % 5) + 1;

    sink.writeln(
      '$id,$type,"$question","$optA","$optB","$optC","$optD","$optE","$optF",$correct,"$explanation",$topic,$subtopic,$difficulty,$tags,,,,',
    );
  }

  await sink.flush();
  await sink.close();
  print('Generated $size questions in $output');
}
