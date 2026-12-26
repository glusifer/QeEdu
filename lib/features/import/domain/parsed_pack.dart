import 'package:qe_edu/features/media/domain/media_item.dart';

import 'validation_finding.dart';

class ParsedMetadata {
  final String packId;
  final String title;
  final int version;
  final String language;
  final String certification;
  final String author;
  final String description;
  final String overview;

  const ParsedMetadata({
    required this.packId,
    required this.title,
    required this.version,
    required this.language,
    this.certification = '',
    this.author = '',
    this.description = '',
    this.overview = '',
  });
}

class ParsedChapterIntro {
  final String summary;
  final String keyPoints;
  final String whyEssential;

  const ParsedChapterIntro({
    this.summary = '',
    this.keyPoints = '',
    this.whyEssential = '',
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

  /// Its pictures and videos. The CSV only names them; the files are filled in
  /// when they are found (see PackReader).
  final List<MediaItem> media;

  /// The line of the file it came from, for findings.
  final int? rowNumber;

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
    this.media = const [],
    this.rowNumber,
  });

  String get mediaJson => MediaItem.encodeList(media);

  ParsedQuestion withMedia(List<MediaItem> media) => ParsedQuestion(
    id: id,
    type: type,
    question: question,
    options: options,
    correctIndices: correctIndices,
    explanation: explanation,
    topic: topic,
    subtopic: subtopic,
    difficulty: difficulty,
    tags: tags,
    reference: reference,
    media: media,
    rowNumber: rowNumber,
  );
}

class ParsedPack {
  final ParsedMetadata? metadata;
  final List<ParsedQuestion> questions;
  final Map<String, ParsedChapterIntro> chapterIntros;
  final List<ValidationFinding> findings;

  const ParsedPack({
    this.metadata,
    required this.questions,
    this.chapterIntros = const {},
    required this.findings,
  });

  bool get hasErrors => findings.any((f) => f.isError);
}
