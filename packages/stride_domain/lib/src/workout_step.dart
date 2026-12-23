import 'workout.dart';

/// One thing to do during a routine: a set of an exercise, or a rest.
sealed class WorkoutStep {
  const WorkoutStep();

  /// How long the step lasts, or null when the user decides (counting reps).
  Duration? get length;
}

class ExerciseStep extends WorkoutStep {
  const ExerciseStep(this.exercise, this.setNumber);

  final Exercise exercise;
  final int setNumber;

  @override
  Duration? get length => switch (exercise.seconds) {
    final seconds? => Duration(seconds: seconds),
    null => null,
  };
}

class RestStep extends WorkoutStep {
  const RestStep(this.seconds);

  final int seconds;

  @override
  Duration get length => Duration(seconds: seconds);
}

/// Turns a routine into a flat list: set, rest, set, rest, … set.
/// There is no rest after the last set.
List<WorkoutStep> stepsFor(RoutineWorkout workout) {
  final steps = [
    for (final exercise in workout.exercises)
      for (var set = 1; set <= exercise.sets; set++) ...[
        ExerciseStep(exercise, set),
        if (exercise.restSeconds > 0) RestStep(exercise.restSeconds),
      ],
  ];
  if (steps.lastOrNull is RestStep) steps.removeLast();
  return steps;
}
