import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/stat_card.dart';
import '../../workouts/presentation/workout_providers.dart';

/// Details of a past workout, with the option to delete it.
Future<void> showSession(
  BuildContext context,
  WidgetRef ref,
  WorkoutSession session,
) async {
  final delete = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SessionSheet(session),
  );
  if (delete != true || !context.mounted) return;

  final sessions = ref.read(sessionsProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  await sessions.delete(session.id);
  // "Undo" is quicker than asking "Are you sure?" every time.
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Text('Workout deleted'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => sessions.save(session),
        ),
      ),
    );
}

class _SessionSheet extends ConsumerWidget {
  const _SessionSheet(this.session);

  final WorkoutSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final day = session.startedAt.relativeTo(ref.watch(todayProvider));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(session.workoutName, style: text.titleLarge),
          Text('$day at ${session.startedAt.time}', style: text.bodySmall),
          const SizedBox(height: AppSpacing.m),
          StatRow(
            children: [
              StatCard(label: 'Time', value: session.duration.clock),
              StatCard(label: 'Calories', value: '${session.calories} kcal'),
              if (session.distanceMeters > 0)
                StatCard(label: 'Distance', value: session.distanceMeters.km)
              else
                StatCard(label: 'Sets', value: '${session.setsDone}'),
            ],
          ),
          if (session.rating case final rating?) ...[
            const SizedBox(height: AppSpacing.m),
            Text('Effort: $rating of 5'),
          ],
          if (session.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            Text(session.note),
          ],
          const SizedBox(height: AppSpacing.m),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete workout'),
          ),
        ],
      ),
    );
  }
}
