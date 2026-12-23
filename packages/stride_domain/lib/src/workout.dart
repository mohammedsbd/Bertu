enum WorkoutCategory { strength, cardio, mobility }

enum WorkoutLevel { easy, medium, hard }

/// A workout is either a list of exercises or an outdoor route.
///
/// The class is sealed, so every `switch` must handle both kinds.
sealed class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.level,
    required this.met,
    required this.estimatedMinutes,
  });

  final String id;
  final String name;
  final String description;
  final WorkoutCategory category;
  final WorkoutLevel level;

  /// Effort compared with sitting still. Used to estimate calories.
  final double met;
  final int estimatedMinutes;
}

/// Exercises done in order, set by set.
class RoutineWorkout extends Workout {
  const RoutineWorkout({
    required super.id,
    required super.name,
    required super.description,
    required super.category,
    required super.level,
    required super.met,
    required super.estimatedMinutes,
    required this.exercises,
  });

  final List<Exercise> exercises;
}

/// A walk, run or ride measured with GPS.
class OutdoorWorkout extends Workout {
  const OutdoorWorkout({
    required super.id,
    required super.name,
    required super.description,
    required super.level,
    required super.met,
    required super.estimatedMinutes,
  }) : super(category: WorkoutCategory.cardio);
}

/// One exercise, measured in repetitions or in seconds.
class Exercise {
  const Exercise.reps(
    this.name, {
    required this.sets,
    required int this.reps,
    this.restSeconds = 45,
    this.tip = '',
  }) : seconds = null;

  const Exercise.timed(
    this.name, {
    required this.sets,
    required int this.seconds,
    this.restSeconds = 30,
    this.tip = '',
  }) : reps = null;

  final String name;
  final int sets;
  final int? reps;
  final int? seconds;
  final int restSeconds;
  final String tip;

  /// For example `3 sets × 12 reps` or `2 sets × 30 s`.
  String get summary {
    final amount = reps != null ? '$reps reps' : '$seconds s';
    return '$sets ${sets == 1 ? 'set' : 'sets'} × $amount';
  }
}
