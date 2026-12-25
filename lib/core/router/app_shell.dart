import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

/// The root application shell containing the bottom navigation bar / navigation rail.
/// Implementation follows §8.12 (responsive navigation).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // S-10, S-20, S-40, S-50 tabs
    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home_filled),
        label: context.l10n.home,
      ),
      NavigationDestination(
        icon: const Icon(Icons.library_books),
        label: context.l10n.library,
      ),
      NavigationDestination(
        icon: const Icon(Icons.insights),
        label: context.l10n.stats,
      ),
      NavigationDestination(
        icon: const Icon(Icons.person),
        label: context.l10n.profile,
      ),
    ];

    final railDestinations = [
      NavigationRailDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home_filled),
        label: Text(context.l10n.home),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.library_books),
        label: Text(context.l10n.library),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.insights),
        label: Text(context.l10n.stats),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.person),
        label: Text(context.l10n.profile),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // §8.12 breakpoints: compact < 840 (for shell), expanded >= 840. A
        // phone held sideways gets the rail too: the bar would take a fifth
        // of its height.
        final sideways =
            constraints.maxWidth > constraints.maxHeight &&
            constraints.maxHeight < 480;
        if (constraints.maxWidth < 840 && !sideways) {
          // Phone: Bottom Navigation Bar
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              destinations: destinations,
            ),
          );
        } else {
          // Tablet/Desktop: Navigation Rail
          return Scaffold(
            body: Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: (index) {
                      navigationShell.goBranch(
                        index,
                        initialLocation: index == navigationShell.currentIndex,
                      );
                    },
                    labelType: NavigationRailLabelType.all,
                    scrollable: true,
                    destinations: railDestinations,
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }
      },
    );
  }
}
