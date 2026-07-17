import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The root application shell containing the bottom navigation bar / navigation rail.
/// Implementation follows §8.12 (responsive navigation).
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // S-10, S-20, S-40, S-50 tabs
    final destinations = [
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_filled),
        label: 'Home',
      ),
      const NavigationDestination(
        icon: Icon(Icons.library_books),
        label: 'Library',
      ),
      const NavigationDestination(
        icon: Icon(Icons.insights),
        label: 'Stats',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    final railDestinations = [
      const NavigationRailDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_filled),
        label: Text('Home'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.library_books),
        label: Text('Library'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.insights),
        label: Text('Stats'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.person),
        label: Text('Profile'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // §8.12 breakpoints: compact < 600, medium 600-839, expanded >= 840
        if (constraints.maxWidth < 600) {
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
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: (index) {
                    navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    );
                  },
                  labelType: NavigationRailLabelType.all,
                  destinations: railDestinations,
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
