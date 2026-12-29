import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/import/domain/csv_exporter.dart';

void main() {
  group('CsvExporter', () {
    test('exports metadata and basic questions', () {
      const pack = Pack(
        id: 1,
        packUid: 'test-pack',
        title: 'Test Pack',
        certification: 'Test Cert',
        version: 1,
        schemaVersion: 1,
        language: 'en',
        author: 'Test Author',
        description: 'Test Desc',
        sourceFile: 'test.csv',
        questionCount: 1,
        isArchived: false,
        isPaused: false,
        importedAt: 1234567890,
        updatedAt: 1234567890,
        overview: '',
      );

      final topics = <Topic>[
        const Topic(
          id: 1,
          packId: 1,
          name: 'Topic 1',
          sortOrder: 1,
          summary: '',
          keyPoints: '',
          whyEssential: '',
          introSeen: false,
        ),
      ];

      final questions = [
        const Question(
          id: 1,
          packId: 1,
          topicId: 1,
          questionUid: 'q1',
          contentHash: 'hash1',
          qtype: 'single',
          stem: 'What is 2+2?',
          optionsJson: '["3", "4", "5"]',
          correctJson: '[1]',
          explanation: 'Math.',
          reference: 'Ref 1',
          subtopic: 'Math',
          difficulty: 1,
          tags: 'math',
          mediaJson: '',
          isActive: true,
        ),
      ];

      final csv = CsvExporter.exportPack(pack, topics, questions);

      expect(csv, contains('# schema: qe-csv/1'));
      expect(csv, contains('# pack_id: test-pack'));
      expect(
        csv,
        contains(
          'id,type,question,option_a,option_b,option_c,option_d,option_e,option_f,correct,explanation,topic,subtopic,difficulty,tags,reference,image,audio,video',
        ),
      );
      expect(
        csv,
        contains(
          'q1,single,What is 2+2?,3,4,5,,,,B,Math.,Topic 1,Math,1,math,Ref 1,,,',
        ),
      );
    });

    test('sanitizes hostile cells', () {
      const pack = Pack(
        id: 1,
        packUid: 'test-pack',
        title: 'Test Pack',
        certification: '',
        version: 1,
        schemaVersion: 1,
        language: 'en',
        author: '',
        description: '',
        sourceFile: 'test.csv',
        questionCount: 1,
        isArchived: false,
        isPaused: false,
        importedAt: 1234567890,
        updatedAt: 1234567890,
        overview: '',
      );

      final questions = [
        const Question(
          id: 1,
          packId: 1,
          topicId: 1,
          questionUid: 'q1',
          contentHash: 'hash1',
          qtype: 'single',
          stem: '=CMD()', // hostile
          optionsJson: '["+1", "-1", "@func"]', // all hostile
          correctJson: '[0]',
          explanation: '',
          reference: '',
          subtopic: '',
          difficulty: 1,
          tags: '',
          mediaJson: '',
          isActive: true,
        ),
      ];

      final csv = CsvExporter.exportPack(pack, <Topic>[], questions);

      // Check that equals, plus, minus, and at are prefixed with single quote
      expect(csv, contains("'=CMD()"));
      expect(csv, contains("'+1"));
      expect(csv, contains("'-1"));
      expect(csv, contains("'@func"));
    });
  });
}
