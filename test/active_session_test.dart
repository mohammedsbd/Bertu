import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride/features/workouts/data/location_tracker.dart';
import 'package:stride/features/workouts/presentation/active_session_notifier.dart';
import 'package:stride/features/workouts/presentation/workout_providers.dart';
import 'package:stride_domain/stride_domain.dart';

import 'helpers.dart';

const _routine = RoutineWorkout(
  id: 'test',
  name: 'Test',
  description: '',
  category: WorkoutCategory.strength,
  level: WorkoutLevel.easy,
  met: 6,
  estimatedMinutes: 5,
  exercises: [Exercise.reps('Squat', sets: 2, reps: 10, restSeconds: 30)],
);

const _run = OutdoorWorkout(
  id: 'run',
  name: 'Run',
  description: '',
  level: WorkoutLevel.medium,
  met: 9,
  estimatedMinutes: 20,
);

void main() {
  /// Runs [body] with a clock that only moves when the test says so.
  void withSession(
    void Function(FakeAsync time, ProviderContainer container) body, {
    LocationTracker? location,
  }) => fakeAsync((time) {
    final container = ProviderContainer(
      overrides: testOverrides(
        location: location,
        clock: () => testNow.add(time.elapsed),
      ),
    );
    body(time, container);
    container.dispose();
  });

  ActiveSession session(ProviderContainer c) => c.read(activeSessionProvider)!;

  test('a rest ends by itself, a set waits for the user', () {
    withSession((time, container) {
      final notifier = container.read(activeSessionProvider.notifier);
      notifier.start(_routine);

      time.elapse(const Duration(minutes: 2));
      expect(session(container).step, isA<ExerciseStep>());
      expect(session(container).stepIndex, 0);

      notifier.nextStep();
      expect(session(container).step, isA<RestStep>());
      time.elapse(const Duration(seconds: 10));
      expect(session(container).stepLeft, const Duration(seconds: 20));

      time.elapse(const Duration(seconds: 20));
      expect(session(container).stepIndex, 2);
      expect(session(container).setsDone, 1);
    });
  });

  test('paused time does not count', () {
    withSession((time, container) {
      final notifier = container.read(activeSessionProvider.notifier);
      notifier.start(_routine);
      time.elapse(const Duration(seconds: 40));
      notifier.pause();
      time.elapse(const Duration(minutes: 5));
      notifier.resume();
      time.elapse(const Duration(seconds: 20));

      expect(session(container).elapsed, const Duration(seconds: 60));
    });
  });

  test('finishing saves the workout to the history', () {
    withSession((time, container) {
      container.listen(sessionsProvider, (_, _) {});
      final notifier = container.read(activeSessionProvider.notifier);
      notifier.start(_routine);
      notifier.nextStep();
      time.elapse(const Duration(minutes: 10));
      notifier.nextStep();
      expect(session(container).allStepsDone, isTrue);

      notifier.finish();
      time.flushMicrotasks();

      expect(container.read(activeSessionProvider), isNull);
      final saved = container.read(sessionsProvider).value!.single;
      expect(saved.setsDone, 2);
      expect(saved.duration, const Duration(minutes: 10));
      // 6 MET × 70 kg × 1/6 hour
      expect(saved.calories, 70);
    });
  });

  test('a run measures distance', () {
    withSession(
      (time, container) {
        container.read(activeSessionProvider.notifier).start(_run);
        time.elapse(const Duration(seconds: 1));

        expect(session(container).gps, GpsStatus.tracking);
        expect(session(container).distanceMeters, closeTo(222, 2));
      },
      location: FakeLocationTracker(
        route: const [
          (lat: 9.000, lng: 38.76),
          (lat: 9.001, lng: 38.76),
          (lat: 9.002, lng: 38.76),
        ],
      ),
    );
  });

  test('a run without location still keeps time', () {
    withSession((time, container) {
      container.read(activeSessionProvider.notifier).start(_run);
      time.elapse(const Duration(seconds: 30));

      expect(session(container).gps, GpsStatus.unavailable);
      expect(session(container).elapsed, const Duration(seconds: 30));
    }, location: FakeLocationTracker(isReady: false));
  });
}
