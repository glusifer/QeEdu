import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';
import 'package:qe_edu/features/media/presentation/media_viewer.dart';
import 'package:qe_edu/features/media/presentation/video_view.dart';

/// The pictures and videos a question shows in one [place]: the pack's first,
/// then the learner's own. Takes no space when there are none.
class QuestionMedia extends ConsumerWidget {
  const QuestionMedia({
    super.key,
    required this.questionId,
    required this.mediaJson,
    required this.place,
    this.onWatching,
  });

  final int questionId;

  /// `questions.media_json`.
  final String mediaJson;
  final MediaPlace place;

  /// Called with true when a video starts or a picture fills the screen, and
  /// with false when that ends.
  final ValueChanged<bool>? onWatching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [
      // Files the pack names but didn't come with were reported at the import.
      ...MediaItem.decodeList(mediaJson).where((m) => m.file != null),
      for (final own in ref.watch(ownMediaProvider(questionId))) own.item,
    ].where((m) => m.place == place).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    final folder = ref.watch(mediaFolderProvider);
    return Padding(
      padding: const EdgeInsets.only(top: QeSpace.lg),
      child: Column(
        spacing: QeSpace.md,
        children: [
          for (final (i, item) in items.indexed)
            _MediaTile(
              key: ValueKey((i, item.file)),
              item: item,
              file: switch (folder) {
                AsyncData(:final value) => File(p.join(value.path, item.file)),
                _ => null,
              },
              onWatching: onWatching,
            ),
        ],
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({
    super.key,
    required this.item,
    required this.file,
    required this.onWatching,
  });

  final MediaItem item;

  /// Null until the media folder is known.
  final File? file;
  final ValueChanged<bool>? onWatching;

  /// Of the screen's height, so an option stays in view below the picture.
  static const _maxShare = 0.45;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = _size(
        constraints.maxWidth,
        MediaQuery.sizeOf(context).height * _maxShare,
      );
      final file = this.file;
      return ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: SizedBox.fromSize(
          size: size,
          child: file == null
              ? null
              : item.kind == MediaKind.video
              ? VideoView(file: file, onWatching: onWatching)
              : _Picture(file: file, size: size, onWatching: onWatching),
        ),
      );
    },
  );

  /// Known before the file is read, so nothing below moves once it is there.
  Size _size(double maxWidth, double maxHeight) {
    if (item.kind == MediaKind.video) {
      // The controls need the full width, also below an upright video.
      final height = maxWidth / (item.aspectRatio ?? 16 / 9);
      return Size(
        maxWidth,
        max(min(height + VideoSurface.controlsHeight, maxHeight), 140),
      );
    }
    final ratio = item.aspectRatio ?? 4 / 3;
    final width = [
      maxWidth,
      maxHeight * ratio,
      // A small picture isn't blown up.
      if (item.width case final own?) max(own.toDouble(), 48.0),
    ].reduce(min);
    return Size(width, width / ratio);
  }
}

class _Picture extends StatelessWidget {
  const _Picture({
    required this.file,
    required this.size,
    required this.onWatching,
  });

  final File file;
  final Size size;
  final ValueChanged<bool>? onWatching;

  Future<void> _open(BuildContext context) async {
    onWatching?.call(true);
    await showPicture(context, file);
    onWatching?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final still =
        media.disableAnimations ||
        (context.dependOnInheritedWidgetOfExactType<QeMotion>()?.reduceMotion ??
            false);
    return Semantics(
      button: true,
      image: true,
      label: context.l10n.pictureOpenFullScreen,
      child: Material(
        // Drawings often have a see-through background and black lines, which
        // would vanish in the dark theme.
        color: Colors.white,
        child: InkWell(
          onTap: () => _open(context),
          // With less motion, an animated picture waits for full screen.
          child: MediaQuery(
            data: media.copyWith(disableAnimations: still),
            child: Image(
              image: ResizeImage(
                FileImage(file),
                width: (size.width * media.devicePixelRatio).ceil(),
                height: (size.height * media.devicePixelRatio).ceil(),
                policy: ResizeImagePolicy.fit,
              ),
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const MediaUnavailable(),
            ),
          ),
        ),
      ),
    );
  }
}

/// In place of a file that is missing or that this phone can't show.
class MediaUnavailable extends StatelessWidget {
  const MediaUnavailable({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QeSpace.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
              Text(
                context.l10n.mediaUnavailable,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
