import 'package:stride_domain/stride_domain.dart';
import 'package:test/test.dart';

void main() {
  test('a session survives saving and loading', () {
    final session = WorkoutSession(
      id: 's1',
      workoutId: 'run',
      workoutName: 'Easy run',
      startedAt: DateTime(2026, 12, 23, 7, 30),
      duration: const Duration(minutes: 25, seconds: 10),
      calories: 260,
      distanceMeters: 4100,
      rating: 3,
      note: 'Felt good',
    );
    final loaded = WorkoutSession.fromJson(session.toJson());
    expect(loaded.toJson(), session.toJson());
    expect(loaded.startedAt, session.startedAt);
  });

  test('a day log survives saving and loading', () {
    final log = DayLog(
      day: DateTime(2026, 12, 23, 20),
      steps: 4200,
      waterGlasses: 5,
      weightKg: 68.5,
      photoIds: const ['p1'],
    );
    final loaded = DayLog.fromJson(log.toJson());
    expect(loaded.toJson(), log.toJson());
    expect(loaded.day, DateTime(2026, 12, 23));
  });

  test('a profile survives saving and loading', () {
    final profile = Profile(
      gender: Gender.female,
      age: 21,
      heightCm: 165,
      weightKg: 60,
      goal: FitnessGoal.getFitter,
      targets: Targets.suggestedFor(FitnessGoal.getFitter),
    );
    expect(Profile.fromJson(profile.toJson()).toJson(), profile.toJson());
  });
}
