import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/study_data_changes.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';

final packsToContinueProvider = FutureProvider<List<Pack>>((ref) {
  ref.watch(studyDataChangesProvider);
  return ref.watch(dbProvider).packsDao.getPacksToContinue(3);
});

/// The packs studied last, one tap away.
class ContinueList extends ConsumerWidget {
  const ContinueList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the old list while a new one loads.
    final packs = ref.watch(packsToContinueProvider).valueOrNull ?? const [];
    if (packs.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            context.l10n.continueLearning,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final pack in packs)
          PackCard(
            pack: pack,
            onTap: () => context.push('/${QeRoutes.library}/${pack.id}'),
          ),
      ],
    );
  }
}
