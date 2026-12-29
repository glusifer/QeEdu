import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

/// "Packs you study: 2 of 3" on Home; opens [StudyPacksSheet].
///
/// Hidden with a single pack, which there is nothing to choose from, and while
/// all are paused: the daily goal card says so then and has the button.
class StudyPacksLine extends StatelessWidget {
  final List<Pack> packs;

  const StudyPacksLine({super.key, required this.packs});

  @override
  Widget build(BuildContext context) {
    final studied = packs.where((p) => !p.isPaused).length;
    if (studied == 0 || packs.length < 2) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => StudyPacksSheet.show(context),
        borderRadius: QeBorderRadius.lg,
        child: QePanel(
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.library_books, color: theme.colorScheme.primary),
              Expanded(
                child: Text(
                  context.l10n.packsYouStudy,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                context.l10n.packsYouStudyCount(studied, packs.length),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every pack with a switch. A pack that is switched off is paused: it stays
/// out of daily study until it is switched on again.
class StudyPacksSheet extends ConsumerStatefulWidget {
  const StudyPacksSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const StudyPacksSheet(),
  );

  @override
  ConsumerState<StudyPacksSheet> createState() => _StudyPacksSheetState();
}

class _StudyPacksSheetState extends ConsumerState<StudyPacksSheet> {
  bool _notSaved = false;

  /// The switch shows what is stored, so one that couldn't be saved stays
  /// where it was.
  Future<void> _setPaused(Pack pack, bool paused) async {
    var saved = true;
    try {
      await ref.read(libraryRepositoryProvider).setPaused(pack.id, paused);
    } catch (_) {
      saved = false;
    }
    if (mounted) setState(() => _notSaved = !saved);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final packs = ref.watch(packsStreamProvider).valueOrNull ?? const [];

    return SafeArea(
      // All of it scrolls: with large text or a phone held sideways the
      // heading alone can fill the screen.
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  context.l10n.packsYouStudy,
                  style: theme.textTheme.headlineSmall,
                ),
                Text(
                  context.l10n.packsYouStudyHint,
                  style: theme.textTheme.bodyMedium,
                ),
                if (_notSaved)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      context.l10n.packSwitchNotSaved,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final pack in packs)
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(
                pack.title,
                textDirection: contentDirection(pack.title),
                textAlign: contentAlign(context),
              ),
              subtitle: pack.isPaused ? Text(context.l10n.paused) : null,
              value: !pack.isPaused,
              onChanged: (study) => _setPaused(pack, !study),
            ),
        ],
      ),
    );
  }
}
