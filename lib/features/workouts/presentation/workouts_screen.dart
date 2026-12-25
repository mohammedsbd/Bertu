import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/async_view.dart';
import '../../profile/presentation/profile_notifier.dart';
import 'workout_detail_screen.dart';
import 'workout_labels.dart';
import 'workout_providers.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  /// The workout in the right pane on wide screens.
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final list = _WorkoutList(
      selectedId: isWide ? _selectedId : null,
      onOpen: (id) => isWide
          ? setState(() => _selectedId = id)
          : context.push('/workouts/$id'),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: isWide
          ? Row(
              children: [
                SizedBox(width: 380, child: list),
                const VerticalDivider(width: 1),
                Expanded(
                  child: switch (_selectedId) {
                    final id? => WorkoutDetailPane(id: id, key: ValueKey(id)),
                    null => const MessageView(
                      title: 'Pick a workout',
                      body: 'Its exercises will show here.',
                    ),
                  },
                ),
              ],
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
                child: list,
              ),
            ),
    );
  }
}

class _WorkoutList extends ConsumerStatefulWidget {
  const _WorkoutList({required this.selectedId, required this.onOpen});

  final String? selectedId;
  final ValueChanged<String> onOpen;

  @override
  ConsumerState<_WorkoutList> createState() => _WorkoutListState();
}

class _WorkoutListState extends ConsumerState<_WorkoutList> {
  late final _search = TextEditingController(
    text: ref.read(workoutFilterProvider).query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilter() {
    _search.clear();
    ref.read(workoutFilterProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(workoutFilterProvider.notifier);
    final category = ref.watch(workoutFilterProvider).category;

    // One scroll view, so the list still has room on a phone held sideways.
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          sliver: SliverToBoxAdapter(
            child: TextField(
              controller: _search,
              onChanged: notifier.search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search workouts',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Row(
              spacing: AppSpacing.s,
              children: [
                for (final option in [null, ...WorkoutCategory.values])
                  ChoiceChip(
                    label: Text(option?.label ?? 'All'),
                    selected: option == category,
                    onSelected: (_) => notifier.choose(option),
                  ),
              ],
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
          sliver: SliverToBoxAdapter(child: WeeklyGoalCard()),
        ),
        switch (ref.watch(filteredWorkoutsProvider)) {
          AsyncData(value: final workouts) when workouts.isNotEmpty =>
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.m),
              sliver: SliverList.separated(
                itemCount: workouts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s),
                itemBuilder: (_, index) {
                  final workout = workouts[index];
                  return _WorkoutTile(
                    workout,
                    key: ValueKey(workout.id),
                    selected: workout.id == widget.selectedId,
                    onTap: () => widget.onOpen(workout.id),
                  );
                },
              ),
            ),
          final other => SliverToBoxAdapter(
            child: AsyncView(
              value: other,
              onRetry: () => ref.invalidate(workoutsProvider),
              builder: (_) => MessageView(
                title: 'No workouts found',
                body: 'Try another word or category.',
                actionLabel: 'Show all workouts',
                onAction: _clearFilter,
              ),
            ),
          ),
        },
      ],
    );
  }
}

/// This week's workouts, with one dot per day.
class WeeklyGoalCard extends ConsumerWidget {
  const WeeklyGoalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final history = ref.watch(historyProvider);
    final target = ref.watch(targetsProvider).workoutsPerWeek;
    final done = history.totalsInWeekOf(today).workouts;
    final activeDays = history.activeDays;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This week', style: text.bodySmall),
            Text(
              done >= target
                  ? 'Weekly goal reached: $done workouts'
                  : '$done of $target workouts',
              style: text.titleMedium,
            ),
            const SizedBox(height: AppSpacing.m),
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final (i, letter) in const [
                    'M',
                    'T',
                    'W',
                    'T',
                    'F',
                    'S',
                    'S',
                  ].indexed)
                    _DayDot(
                      letter: letter,
                      active: activeDays.contains(today.weekStart.addDays(i)),
                      colors: colors,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.letter,
    required this.active,
    required this.colors,
  });

  final String letter;
  final bool active;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: active
          ? colors.primaryContainer
          : colors.surfaceContainerHighest,
      child: active
          ? Icon(Icons.check, size: 16, color: colors.onPrimaryContainer)
          : Text(letter, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  const _WorkoutTile(
    this.workout, {
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Workout workout;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: selected ? colors.primaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.xs,
        ),
        selected: selected,
        selectedColor: colors.onPrimaryContainer,
        leading: Icon(workout.icon),
        title: Text(workout.name),
        subtitle: Text(
          '${workout.estimatedMinutes} min · ${workout.level.label}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
