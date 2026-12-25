import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/widgets/async_view.dart';
import '../../profile/presentation/profile_notifier.dart';
import 'active_session_notifier.dart';
import 'workout_labels.dart';
import 'workout_providers.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(child: WorkoutDetailPane(id: id)),
    );
  }
}

/// What is in a workout, and the button to start it. Fills a phone screen, or
/// the right side of the Workouts screen on a tablet.
class WorkoutDetailPane extends ConsumerWidget {
  const WorkoutDetailPane({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(workoutsProvider),
      onRetry: () => ref.invalidate(workoutsProvider),
      builder: (workouts) {
        final workout = workouts.where((w) => w.id == id).firstOrNull;
        if (workout == null) {
          return MessageView(
            title: 'This workout is not here any more',
            body: 'Pick another one from the list.',
            actionLabel: 'See all workouts',
            onAction: () => context.go('/workouts'),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Details(workout)),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: FilledButton(
                    onPressed: () {
                      ref.read(activeSessionProvider.notifier).start(workout);
                      context.go('/session');
                    },
                    child: const Text('Start workout'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.workout);

  final Workout workout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final calories = caloriesBurned(
      met: workout.met,
      weightKg: ref.watch(profileProvider).value?.weightKg ?? 70,
      duration: Duration(minutes: workout.estimatedMinutes),
    );

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Icon(workout.icon, size: 72, color: colors.onPrimaryContainer),
        ),
        const SizedBox(height: AppSpacing.m),
        Text(workout.name, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(workout.description),
        const SizedBox(height: AppSpacing.m),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            Chip(label: Text('${workout.estimatedMinutes} min')),
            Chip(label: Text(workout.level.label)),
            Chip(label: Text('About $calories kcal')),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        ...switch (workout) {
          RoutineWorkout(:final exercises) => [
            for (final exercise in exercises)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: _ExerciseCard(exercise),
              ),
          ],
          OutdoorWorkout() => const [
            Card(
              child: ListTile(
                leading: Icon(Icons.location_on_outlined),
                title: Text('Uses your location'),
                subtitle: Text(
                  'Only while the workout runs. Without it, Stride still '
                  'times your workout.',
                ),
              ),
            ),
          ],
        },
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard(this.exercise);

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: AppSpacing.s,
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(exercise.summary),
              ],
            ),
            Text(exercise.tip, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
