/// What the app shows a file as. Animated images are images: Flutter plays
/// GIF, animated WebP and animated PNG by itself.
enum MediaKind { image, video }

/// A file type the app can show, told by the first bytes of the file. The name
/// can't be trusted: phones and chat apps rename files freely.
enum MediaType {
  png('png', MediaKind.image),
  jpeg('jpg', MediaKind.image),
  gif('gif', MediaKind.image),
  webp('webp', MediaKind.image),
  bmp('bmp', MediaKind.image),

  /// What many phone cameras save. Android 9 and later can show it.
  heic('heic', MediaKind.image),
  mp4('mp4', MediaKind.video),
  webm('webm', MediaKind.video);

  const MediaType(this.extension, this.kind);

  final String extension;
  final MediaKind kind;

  /// The largest file accepted. Every file is copied into the app and into
  /// backups, so a film has no place in a question.
  int get maxBytes => switch (kind) {
    MediaKind.image => 20 * 1024 * 1024,
    MediaKind.video => 100 * 1024 * 1024,
  };

  /// How many bytes [of] needs.
  static const headerLength = 16;

  /// The type of a file that starts with [header]; null when the app can't
  /// show it.
  static MediaType? of(List<int> header) {
    bool has(String text, [int at = 0]) {
      if (header.length < at + text.length) return false;
      for (var i = 0; i < text.length; i++) {
        if (header[at + i] != text.codeUnitAt(i)) return false;
      }
      return true;
    }

    if (has('\x89PNG')) return png;
    if (has('\xFF\xD8\xFF')) return jpeg;
    if (has('GIF8')) return gif;
    if (has('RIFF') && has('WEBP', 8)) return webp;
    if (has('BM')) return bmp;
    if (has('\x1A\x45\xDF\xA3')) return webm; // Matroska too
    if (has('ftyp', 4)) {
      const still = ['heic', 'heix', 'heim', 'heis', 'mif1', 'msf1'];
      if (still.any((brand) => has(brand, 8))) return heic;
      if (has('avif', 8) || has('avis', 8)) return null;
      return mp4; // also .m4v, .mov and .3gp
    }
    return null;
  }
}
