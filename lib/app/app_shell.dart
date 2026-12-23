import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/presentation/step_sync.dart';
import 'spacing.dart';

/// The four main places: a bottom bar on phones, a side rail on wide screens.
class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const _places = [
    (icon: Icons.home_outlined, selected: Icons.home, label: 'Home'),
    (
      icon: Icons.fitness_center_outlined,
      selected: Icons.fitness_center,
      label: 'Workouts',
    ),
    (icon: Icons.bar_chart_outlined, selected: Icons.bar_chart, label: 'Stats'),
    (icon: Icons.person_outline, selected: Icons.person, label: 'Profile'),
  ];

  /// Tapping the current place again goes back to its first screen.
  void _open(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(stepSyncProvider);

    if (MediaQuery.sizeOf(context).width >= Breakpoints.medium) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _open,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final place in _places)
                  NavigationRailDestination(
                    icon: Icon(place.icon),
                    selectedIcon: Icon(place.selected),
                    label: Text(place.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      );
    }

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _open,
        destinations: [
          for (final place in _places)
            NavigationDestination(
              icon: Icon(place.icon),
              selectedIcon: Icon(place.selected),
              label: place.label,
            ),
        ],
      ),
    );
  }
}
