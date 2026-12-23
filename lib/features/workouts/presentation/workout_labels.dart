import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

extension CategoryLabel on WorkoutCategory {
  String get label => switch (this) {
    WorkoutCategory.strength => 'Strength',
    WorkoutCategory.cardio => 'Cardio',
    WorkoutCategory.mobility => 'Mobility',
  };
}

extension LevelLabel on WorkoutLevel {
  String get label => switch (this) {
    WorkoutLevel.easy => 'Easy',
    WorkoutLevel.medium => 'Medium',
    WorkoutLevel.hard => 'Hard',
  };
}

extension WorkoutIcon on Workout {
  IconData get icon => switch (this) {
    OutdoorWorkout(id: 'ride') => Icons.directions_bike,
    OutdoorWorkout(id: 'walk') => Icons.directions_walk,
    OutdoorWorkout() => Icons.directions_run,
    RoutineWorkout(:final category) => switch (category) {
      WorkoutCategory.strength => Icons.fitness_center,
      WorkoutCategory.cardio => Icons.timer_outlined,
      WorkoutCategory.mobility => Icons.self_improvement,
    },
  };
}
