import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';

class ContinueList extends ConsumerWidget {
  const ContinueList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packsAsync = ref.watch(packsStreamProvider);

    return packsAsync.when(
      data: (packs) {
        if (packs.isEmpty) {
          return const SizedBox.shrink();
        }

        // We can limit to 3 for the home screen
        final displayPacks = packs.take(3).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              child: Text(
                context.l10n.continueLearning,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ...displayPacks.map(
              (pack) => PackCard(
                pack: pack,
                onTap: () {
                  context.push('/${QeRoutes.library}/${pack.id}');
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => const SizedBox.shrink(),
    );
  }
}
