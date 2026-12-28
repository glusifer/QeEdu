import 'dart:convert';

import 'package:qe_edu/features/media/domain/media_type.dart';

/// Where a picture or video is shown.
enum MediaPlace {
  /// Under the question, before the options.
  question,

  /// In the explanation. It may give the answer away, so it stays hidden until
  /// the question is answered.
  explanation,
}

/// A picture or video of a question.
class MediaItem {
  const MediaItem({
    required this.name,
    required this.place,
    this.file,
    this.kind = MediaKind.image,
    this.bytes = 0,
    this.width,
    this.height,
  });

  /// What the pack's author called it, such as `images/crack.png`.
  final String name;
  final MediaPlace place;

  /// The file in the media folder (see MediaStore); null when the pack names a
  /// file it didn't come with.
  final String? file;
  final MediaKind kind;
  final int bytes;

  /// In pixels, known for images. They keep the space of the picture free
  /// while it loads: options that jump down under a finger would be answered
  /// by mistake.
  final int? width;
  final int? height;

  double? get aspectRatio {
    final (w, h) = (width, height);
    return w == null || h == null || w <= 0 || h <= 0 ? null : w / h;
  }

  /// This item, showing the same file as [other].
  MediaItem withFileOf(MediaItem other) => MediaItem(
    name: name,
    place: place,
    file: other.file,
    kind: other.kind,
    bytes: other.bytes,
    width: other.width,
    height: other.height,
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'place': place.name,
    if (file != null) ...{
      'file': file,
      'kind': kind.name,
      'bytes': bytes,
      'width': ?width,
      'height': ?height,
    },
  };

  static MediaItem? _fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['name'];
    if (name is! String) return null;
    return MediaItem(
      name: name,
      place: json['place'] == MediaPlace.explanation.name
          ? MediaPlace.explanation
          : MediaPlace.question,
      file: json['file'] as String?,
      kind: json['kind'] == MediaKind.video.name
          ? MediaKind.video
          : MediaKind.image,
      bytes: json['bytes'] as int? ?? 0,
      width: json['width'] as int?,
      height: json['height'] as int?,
    );
  }

  static String encodeList(List<MediaItem> items) =>
      jsonEncode([for (final item in items) item.toJson()]);

  /// Reads `questions.media_json`. Older versions stored bare names there,
  /// some of them as broken JSON; they had no files, so nothing is lost.
  static List<MediaItem> decodeList(String json) {
    if (json.isEmpty || json == '[]') return const [];
    try {
      return [for (final e in jsonDecode(json) as List) ?_fromJson(e)];
    } catch (_) {
      return const [];
    }
  }
}
