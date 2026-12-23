import 'package:stride_domain/stride_domain.dart';

/// Workouts that ship with the app. None of them needs equipment.
class BundledWorkoutRepository implements WorkoutRepository {
  const BundledWorkoutRepository();

  @override
  Future<List<Workout>> all() async => _workouts;
}

const _workouts = <Workout>[
  RoutineWorkout(
    id: 'full-body-basics',
    name: 'Full body basics',
    description: 'A steady first workout for legs, arms and core.',
    category: WorkoutCategory.strength,
    level: WorkoutLevel.easy,
    met: 4.5,
    estimatedMinutes: 18,
    exercises: [
      Exercise.reps(
        'Squat',
        sets: 3,
        reps: 12,
        tip: 'Sit back as if there is a chair behind you.',
      ),
      Exercise.reps(
        'Push-up',
        sets: 3,
        reps: 8,
        tip: 'Too hard? Put your knees on the floor.',
      ),
      Exercise.reps(
        'Glute bridge',
        sets: 3,
        reps: 12,
        tip: 'Push through your heels and pause at the top.',
      ),
      Exercise.timed(
        'Plank',
        sets: 2,
        seconds: 30,
        tip: 'Keep a straight line from head to heels.',
      ),
    ],
  ),
  RoutineWorkout(
    id: 'upper-body',
    name: 'Upper body',
    description: 'Chest, shoulders and arms using your own weight.',
    category: WorkoutCategory.strength,
    level: WorkoutLevel.medium,
    met: 5,
    estimatedMinutes: 20,
    exercises: [
      Exercise.reps(
        'Push-up',
        sets: 4,
        reps: 10,
        tip: 'Keep your elbows close to your body.',
      ),
      Exercise.reps(
        'Chair dip',
        sets: 3,
        reps: 10,
        tip: 'Use a chair that cannot slide.',
      ),
      Exercise.reps(
        'Pike push-up',
        sets: 3,
        reps: 8,
        tip: 'Lift your hips and lower your head between your hands.',
      ),
      Exercise.timed(
        'Side plank',
        sets: 2,
        seconds: 25,
        tip: 'Change sides after the first set.',
      ),
    ],
  ),
  RoutineWorkout(
    id: 'legs-and-core',
    name: 'Legs and core',
    description: 'Stronger legs and a steady middle.',
    category: WorkoutCategory.strength,
    level: WorkoutLevel.medium,
    met: 5.5,
    estimatedMinutes: 22,
    exercises: [
      Exercise.reps(
        'Reverse lunge',
        sets: 3,
        reps: 12,
        tip: 'Step back and change legs each time.',
      ),
      Exercise.reps('Squat', sets: 4, reps: 15, tip: 'Keep your chest up.'),
      Exercise.reps(
        'Calf raise',
        sets: 3,
        reps: 15,
        tip: 'Hold a wall for balance.',
      ),
      Exercise.timed(
        'Hollow hold',
        sets: 3,
        seconds: 20,
        tip: 'Press your lower back into the floor.',
      ),
    ],
  ),
  RoutineWorkout(
    id: 'quick-intervals',
    name: 'Quick intervals',
    description: 'Short, fast rounds for days with little time.',
    category: WorkoutCategory.cardio,
    level: WorkoutLevel.hard,
    met: 8,
    estimatedMinutes: 10,
    exercises: [
      Exercise.timed(
        'Jumping jacks',
        sets: 3,
        seconds: 40,
        restSeconds: 20,
        tip: 'Land softly.',
      ),
      Exercise.timed(
        'Mountain climbers',
        sets: 3,
        seconds: 40,
        restSeconds: 20,
        tip: 'Keep your hips low.',
      ),
      Exercise.timed(
        'High knees',
        sets: 3,
        seconds: 40,
        restSeconds: 20,
        tip: 'Pump your arms.',
      ),
    ],
  ),
  OutdoorWorkout(
    id: 'walk',
    name: 'Walk',
    description: 'A walk at your own pace, with your route and distance.',
    level: WorkoutLevel.easy,
    met: 3.5,
    estimatedMinutes: 30,
  ),
  OutdoorWorkout(
    id: 'run',
    name: 'Run',
    description: 'Run outside and see your distance and pace.',
    level: WorkoutLevel.medium,
    met: 9,
    estimatedMinutes: 25,
  ),
  OutdoorWorkout(
    id: 'ride',
    name: 'Bike ride',
    description: 'Ride outside and see how far you went.',
    level: WorkoutLevel.medium,
    met: 7,
    estimatedMinutes: 40,
  ),
  RoutineWorkout(
    id: 'morning-stretch',
    name: 'Morning stretch',
    description: 'Wake up your back, hips and shoulders.',
    category: WorkoutCategory.mobility,
    level: WorkoutLevel.easy,
    met: 2.5,
    estimatedMinutes: 7,
    exercises: [
      Exercise.timed(
        'Cat and cow',
        sets: 2,
        seconds: 40,
        restSeconds: 10,
        tip: 'Move slowly with your breath.',
      ),
      Exercise.timed(
        'Child’s pose',
        sets: 1,
        seconds: 60,
        restSeconds: 10,
        tip: 'Reach your hands forward and relax.',
      ),
      Exercise.timed(
        'Hip flexor stretch',
        sets: 2,
        seconds: 45,
        restSeconds: 10,
        tip: 'Change legs after the first set.',
      ),
      Exercise.timed(
        'Shoulder rolls',
        sets: 2,
        seconds: 30,
        restSeconds: 10,
        tip: 'Forward first, then backward.',
      ),
    ],
  ),
  RoutineWorkout(
    id: 'desk-break',
    name: 'Desk break',
    description: 'Five minutes to loosen up after sitting.',
    category: WorkoutCategory.mobility,
    level: WorkoutLevel.easy,
    met: 2.5,
    estimatedMinutes: 5,
    exercises: [
      Exercise.timed(
        'Neck stretch',
        sets: 2,
        seconds: 30,
        restSeconds: 10,
        tip: 'Ear to shoulder, one side per set.',
      ),
      Exercise.timed(
        'Chest opener',
        sets: 2,
        seconds: 30,
        restSeconds: 10,
        tip: 'Join your hands behind your back.',
      ),
      Exercise.reps(
        'Slow squat',
        sets: 2,
        reps: 8,
        restSeconds: 20,
        tip: 'Three seconds down, one second up.',
      ),
    ],
  ),
];
