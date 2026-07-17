import 'validation_finding.dart';

class ParsedMetadata {
  final String packId;
  final String title;
  final int version;
  final String language;
  final String certification;
  final String author;
  final String description;

  const ParsedMetadata({
    required this.packId,
    required this.title,
    required this.version,
    required this.language,
    this.certification = '',
    this.author = '',
    this.description = '',
  });
}

class ParsedQuestion {
  final String id;
  final String type;
  final String question;
  final List<String> options;
  final List<int> correctIndices;
  final String explanation;
  final String topic;
  final String subtopic;
  final int difficulty;
  final List<String> tags;
  final String reference;
  final String mediaJson;

  const ParsedQuestion({
    required this.id,
    required this.type,
    required this.question,
    required this.options,
    required this.correctIndices,
    this.explanation = '',
    required this.topic,
    this.subtopic = '',
    required this.difficulty,
    required this.tags,
    this.reference = '',
    this.mediaJson = '[]',
  });
}

class ParsedPack {
  final ParsedMetadata? metadata;
  final List<ParsedQuestion> questions;
  final List<ValidationFinding> findings;

  const ParsedPack({
    this.metadata,
    required this.questions,
    required this.findings,
  });

  bool get hasErrors => findings.any((f) => f.isError);
}
