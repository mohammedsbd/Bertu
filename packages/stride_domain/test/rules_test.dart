import 'package:stride_domain/stride_domain.dart';
import 'package:test/test.dart';

void main() {
  test('calories use MET, weight and time', () {
    expect(
      caloriesBurned(met: 9, weightKg: 70, duration: const Duration(hours: 1)),
      630,
    );
  });

  group('milestones', () {
    test('before the first workout', () {
      expect(milestoneProgress(0), (reached: null, next: 1, fraction: 0.0));
    });

    test('between two milestones', () {
      expect(milestoneProgress(8), (reached: 5, next: 10, fraction: 0.8));
    });
  });

  group('new steps', () {
    final now = DateTime(2026, 12, 23, 12);

    test('the first reading adds nothing', () {
      expect(newSteps(previous: null, current: (sensorTotal: 500, at: now)), 0);
    });

    test('adds the difference', () {
      expect(
        newSteps(
          previous: (sensorTotal: 500, at: now),
          current: (sensorTotal: 620, at: now),
        ),
        120,
      );
    });

    test('handles a phone restart', () {
      expect(
        newSteps(
          previous: (sensorTotal: 500, at: now),
          current: (sensorTotal: 40, at: now),
        ),
        40,
      );
    });

    test('ignores steps from a gap of several days', () {
      expect(
        newSteps(
          previous: (sensorTotal: 500, at: DateTime(2026, 12, 20)),
          current: (sensorTotal: 30000, at: now),
        ),
        0,
      );
    });
  });

  test('distance between two points', () {
    const bits = (lat: 9.0108, lng: 38.7613);
    const oneMinuteNorth = (lat: 9.0108 + 1 / 60, lng: 38.7613);
    // One minute of latitude is one nautical mile, about 1,853 m.
    expect(metersBetween(bits, oneMinuteNorth), closeTo(1853, 3));
  });

  test('a routine becomes sets with rests between them', () {
    const workout = RoutineWorkout(
      id: 'w',
      name: 'Test',
      description: '',
      category: WorkoutCategory.strength,
      level: WorkoutLevel.easy,
      met: 5,
      estimatedMinutes: 5,
      exercises: [
        Exercise.reps('Squat', sets: 2, reps: 10),
        Exercise.timed('Plank', sets: 1, seconds: 30),
      ],
    );

    final steps = stepsFor(workout);

    expect(steps, [
      isA<ExerciseStep>(),
      isA<RestStep>(),
      isA<ExerciseStep>(),
      isA<RestStep>(),
      isA<ExerciseStep>(),
    ]);
    expect(steps.first.length, isNull);
    expect(steps.last.length, const Duration(seconds: 30));
  });
}
