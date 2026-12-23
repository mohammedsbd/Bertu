import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/progress_rings.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/week_bars.dart';
import '../../workouts/presentation/workout_providers.dart';
import 'dashboard_providers.dart';
import 'day_log_notifier.dart';

/// Active minutes and steps against the daily targets.
class RingsCard extends ConsumerWidget {
  const RingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:log, :activity, :targets) = ref.watch(daySummaryProvider);
    final day = ref.watch(selectedDayProvider);
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          spacing: AppSpacing.l,
          children: [
            ExcludeSemantics(
              child: ProgressRings(
                rings: [
                  (
                    value: activity.minutes / targets.activeMinutes,
                    color: colors.primary,
                  ),
                  (value: log.steps / targets.steps, color: colors.tertiary),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s,
                children: [
                  Text(
                    day.relativeTo(ref.watch(todayProvider)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  _RingLabel(
                    color: colors.primary,
                    label: 'Active minutes',
                    value: activity.minutes,
                    target: targets.activeMinutes,
                  ),
                  _RingLabel(
                    color: colors.tertiary,
                    label: 'Steps',
                    value: log.steps,
                    target: targets.steps,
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

class _RingLabel extends StatelessWidget {
  const _RingLabel({
    required this.color,
    required this.label,
    required this.value,
    required this.target,
  });

  final Color color;
  final String label;
  final int value;
  final int target;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: AppSpacing.xs,
          children: [
            Icon(Icons.circle, size: 10, color: color),
            Expanded(child: Text(label, style: text.bodySmall)),
          ],
        ),
        Text.rich(
          TextSpan(
            text: value.grouped,
            style: text.titleLarge,
            children: [
              TextSpan(text: ' of ${target.grouped}', style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class MetricCards extends ConsumerWidget {
  const MetricCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref.watch(daySummaryProvider).activity;
    final streak = ref.watch(historyProvider).streak(ref.watch(todayProvider));
    return StatRow(
      children: [
        StatCard(label: 'Calories', value: activity.calories.grouped),
        StatCard(label: 'Distance', value: activity.distanceMeters.km),
        StatCard(label: 'Streak', value: streak.counted('day')),
      ],
    );
  }
}

/// One suggestion, so the user does not have to choose from the whole list.
class NextWorkoutCard extends ConsumerWidget {
  const NextWorkoutCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(suggestedWorkoutProvider);
    if (workout == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Next workout', style: text.bodySmall),
                  Text(workout.name, style: text.titleMedium),
                  Text(
                    '${workout.estimatedMinutes} min',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: () => context.push('/workouts/${workout.id}'),
              child: const Text('View'),
            ),
          ],
        ),
      ),
    );
  }
}

class WaterCard extends ConsumerWidget {
  const WaterCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:log, activity: _, :targets) = ref.watch(daySummaryProvider);
    final notifier = ref.read(dayLogsProvider.notifier);
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          spacing: AppSpacing.s,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Water', style: text.bodySmall),
                  Text(
                    '${log.waterGlasses} of ${targets.waterGlasses} glasses',
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
            IconButton.outlined(
              tooltip: 'Remove a glass',
              icon: const Icon(Icons.remove),
              onPressed: log.waterGlasses == 0
                  ? null
                  : () => notifier.addWater(log.day, -1),
            ),
            IconButton.filled(
              tooltip: 'Add a glass',
              icon: const Icon(Icons.add),
              onPressed: () => notifier.addWater(log.day, 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Active minutes for each day of the week.
class WeekCard extends ConsumerWidget {
  const WeekCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final history = ref.watch(historyProvider);
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active this week', style: text.bodySmall),
            Text(
              '${history.totalsInWeekOf(today).minutes.grouped} min',
              style: text.titleMedium,
            ),
            const SizedBox(height: AppSpacing.m),
            SizedBox(
              height: 140,
              child: WeekBars(
                points: history.weekOf(today),
                highlighted: ref.watch(selectedDayProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
