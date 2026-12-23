import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../auth/presentation/auth_notifier.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../data/bundled_workout_repository.dart';
import '../data/local_session_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => const BundledWorkoutRepository(),
);

final workoutsProvider = FutureProvider<List<Workout>>(
  (ref) => ref.watch(workoutRepositoryProvider).all(),
);

/// The search text and category chosen on the Workouts screen.
typedef WorkoutFilter = ({String query, WorkoutCategory? category});

final workoutFilterProvider =
    NotifierProvider<WorkoutFilterNotifier, WorkoutFilter>(
      WorkoutFilterNotifier.new,
    );

class WorkoutFilterNotifier extends Notifier<WorkoutFilter> {
  @override
  WorkoutFilter build() => (query: '', category: null);

  void search(String query) => state = (query: query, category: state.category);

  void choose(WorkoutCategory? category) =>
      state = (query: state.query, category: category);

  void clear() => state = (query: '', category: null);
}

final filteredWorkoutsProvider = Provider<AsyncValue<List<Workout>>>((ref) {
  final (:query, :category) = ref.watch(workoutFilterProvider);
  final words = query.trim().toLowerCase();
  return ref
      .watch(workoutsProvider)
      .whenData(
        (workouts) => workouts
            .where((w) => category == null || w.category == category)
            .where((w) => w.name.toLowerCase().contains(words))
            .toList(),
      );
});

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => LocalSessionRepository(ref.watch(userStoreProvider)),
);

/// Finished workouts, newest first.
final sessionsProvider =
    AsyncNotifierProvider<SessionsNotifier, List<WorkoutSession>>(
      SessionsNotifier.new,
    );

class SessionsNotifier extends AsyncNotifier<List<WorkoutSession>> {
  @override
  Future<List<WorkoutSession>> build() async =>
      _sorted(await ref.watch(sessionRepositoryProvider).all());

  /// Adds the session, or replaces the one with the same id.
  Future<void> save(WorkoutSession session) async {
    await future;
    final others = state.requireValue.where((s) => s.id != session.id);
    state = AsyncData(_sorted([...others, session]));
    await ref.read(sessionRepositoryProvider).save(session);
  }

  Future<void> delete(String id) async {
    await future;
    state = AsyncData(state.requireValue.where((s) => s.id != id).toList());
    await ref.read(sessionRepositoryProvider).delete(id);
  }

  List<WorkoutSession> _sorted(List<WorkoutSession> sessions) =>
      sessions..sort((a, b) => b.startedAt.compareTo(a.startedAt));
}

final historyProvider = Provider<ActivityHistory>(
  (ref) => ActivityHistory(ref.watch(sessionsProvider).value ?? const []),
);

/// A workout that fits the user's goal and was not done recently.
/// Easier workouts come first, so beginners do not start with a hard one.
final suggestedWorkoutProvider = Provider<Workout?>((ref) {
  final workouts = ref.watch(workoutsProvider).value ?? const [];
  final sessions = ref.watch(historyProvider).sessions;
  final category = switch (ref.watch(profileProvider).value?.goal) {
    FitnessGoal.buildMuscle => WorkoutCategory.strength,
    FitnessGoal.loseWeight || FitnessGoal.getFitter => WorkoutCategory.cardio,
    FitnessGoal.stayActive || null => WorkoutCategory.mobility,
  };

  // Sessions are newest first, so a higher position means longer ago.
  int lastDone(Workout workout) {
    final position = sessions.indexWhere((s) => s.workoutId == workout.id);
    return position == -1 ? sessions.length : position;
  }

  final fitting = workouts.where((w) => w.category == category).toList()
    ..sort((a, b) => a.level.index.compareTo(b.level.index));
  return fitting.fold<Workout?>(
    null,
    (best, w) => best == null || lastDone(w) > lastDone(best) ? w : best,
  );
});
