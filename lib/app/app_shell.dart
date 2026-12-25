import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/presentation/step_sync.dart';
import '../features/quick_add/presentation/quick_add_sheet.dart';
import 'spacing.dart';

typedef _Place = ({IconData icon, IconData selected, String label});

/// The four main places: a bottom bar on phones, a side rail on wide screens.
class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  /// Where the + button goes in the bottom bar.
  static const _addPosition = 2;

  static const _places = <_Place>[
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
    final colors = Theme.of(context).colorScheme;
    void quickAdd() => unawaited(showQuickAdd(context, ref));

    if (MediaQuery.sizeOf(context).width >= Breakpoints.medium) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _open,
              labelType: NavigationRailLabelType.all,
              scrollable: true,
              leading: FloatingActionButton(
                tooltip: 'Add to today',
                elevation: 0,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                onPressed: quickAdd,
                child: const Icon(Icons.add),
              ),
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
        // The + button sits in the middle, so places after it move by one.
        selectedIndex: shell.currentIndex < _addPosition
            ? shell.currentIndex
            : shell.currentIndex + 1,
        onDestinationSelected: (position) => switch (position) {
          _addPosition => quickAdd(),
          < _addPosition => _open(position),
          _ => _open(position - 1),
        },
        destinations: [
          for (final place in _places.take(_addPosition)) _destination(place),
          NavigationDestination(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: const Icon(Icons.add),
            ),
            label: 'Add',
            tooltip: 'Add to today',
          ),
          for (final place in _places.skip(_addPosition)) _destination(place),
        ],
      ),
    );
  }

  NavigationDestination _destination(_Place place) => NavigationDestination(
    icon: Icon(place.icon),
    selectedIcon: Icon(place.selected),
    label: place.label,
  );
}
