import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/services/file_picker_service.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';

/// Opens [OwnMediaSheet].
class OwnMediaButton extends ConsumerWidget {
  const OwnMediaButton({super.key, required this.questionId});

  final int questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOwn = ref.watch(ownMediaProvider(questionId)).isNotEmpty;
    return IconButton(
      tooltip: context.l10n.yourPicturesAndVideos,
      icon: Icon(
        hasOwn ? Icons.photo_library : Icons.add_photo_alternate_outlined,
        color: hasOwn ? Theme.of(context).colorScheme.primary : null,
      ),
      onPressed: () => unawaited(OwnMediaSheet.show(context, questionId)),
    );
  }
}

/// The learner's own pictures and videos of a question: add one, choose where
/// it is shown, delete it.
class OwnMediaSheet extends ConsumerStatefulWidget {
  const OwnMediaSheet({super.key, required this.questionId});

  final int questionId;

  static Future<void> show(BuildContext context, int questionId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => OwnMediaSheet(questionId: questionId),
      );

  @override
  ConsumerState<OwnMediaSheet> createState() => _OwnMediaSheetState();
}

class _OwnMediaSheetState extends ConsumerState<OwnMediaSheet> {
  bool _adding = false;

  /// Shown in the sheet, which would cover a snack bar.
  String? _error;

  Future<void> _add() async {
    final picker = ref.read(filePickerProvider);
    final media = ref.read(ownMediaRepositoryProvider);
    final l10n = context.l10n;
    setState(() {
      _adding = true;
      _error = null;
    });
    String? error;
    try {
      final file = await picker.pickMedia();
      if (file != null) await media.add(widget.questionId, file);
    } on MediaException catch (e) {
      error = switch (e.problem) {
        MediaProblem.unsupported => l10n.mediaUnsupported,
        MediaProblem.tooLarge => l10n.mediaTooLarge,
        MediaProblem.damaged => l10n.mediaDamaged,
      };
    } catch (e) {
      error = l10n.mediaNotAdded('$e');
    }
    await picker.forgetPicked();
    if (!mounted) return;
    setState(() {
      _adding = false;
      _error = error;
    });
  }

  Future<void> _delete(int id) async {
    final l10n = context.l10n;
    final media = ref.read(ownMediaRepositoryProvider);
    if (await QeConfirmDialog.show(
      context,
      title: l10n.deleteMediaTitle,
      content: l10n.deleteMediaHint,
      confirmLabel: l10n.delete,
      isDestructive: true,
    )) {
      await media.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final own = ref.watch(ownMediaProvider(widget.questionId));
    final folder = ref.watch(mediaFolderProvider).valueOrNull;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(QeSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.yourPicturesAndVideos,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Text(
              l10n.yourMediaHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: QeSpace.md),
            for (final media in own)
              Padding(
                key: ValueKey(media.id),
                padding: const EdgeInsets.symmetric(vertical: QeSpace.xs),
                child: Row(
                  children: [
                    _Thumbnail(item: media.item, folder: folder),
                    const SizedBox(width: QeSpace.md),
                    Expanded(
                      child: DropdownButton<MediaPlace>(
                        isExpanded: true,
                        itemHeight: null,
                        value: media.item.place,
                        items: [
                          for (final place in MediaPlace.values)
                            DropdownMenuItem(
                              value: place,
                              child: Text(switch (place) {
                                MediaPlace.question => l10n.withTheQuestion,
                                MediaPlace.explanation =>
                                  l10n.withTheExplanation,
                              }),
                            ),
                        ],
                        onChanged: (place) => unawaited(
                          ref
                              .read(ownMediaRepositoryProvider)
                              .move(media.id, place!),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.delete,
                      onPressed: () => unawaited(_delete(media.id)),
                    ),
                  ],
                ),
              ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: QeSpace.sm),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ),
            const SizedBox(height: QeSpace.sm),
            FilledButton.icon(
              onPressed: _adding ? null : () => unawaited(_add()),
              icon: _adding
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: Text(l10n.addPictureOrVideo),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item, required this.folder});

  final MediaItem item;
  final Directory? folder;

  @override
  Widget build(BuildContext context) {
    final folder = this.folder;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: SizedBox.square(
        dimension: 56,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: folder == null || item.kind == MediaKind.video
              ? const Icon(Icons.movie_outlined)
              : Image(
                  image: ResizeImage(
                    FileImage(File(p.join(folder.path, item.file))),
                    width: 224,
                    height: 224,
                    policy: ResizeImagePolicy.fit,
                  ),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
        ),
      ),
    );
  }
}
