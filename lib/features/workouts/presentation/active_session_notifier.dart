import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../core/clock.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../data/location_tracker.dart';
import 'workout_providers.dart';

enum GpsStatus { notNeeded, searching, tracking, unavailable }

/// The workout the user is doing right now.
class ActiveSession {
  const ActiveSession({
    required this.workout,
    required this.startedAt,
    required this.steps,
    this.elapsed = Duration.zero,
    this.isPaused = false,
    this.stepIndex = 0,
    this.stepElapsed = Duration.zero,
    this.gps = GpsStatus.notNeeded,
    this.route = const [],
    this.distanceMeters = 0,
  });

  final Workout workout;
  final DateTime startedAt;

  /// Empty for an outdoor workout.
  final List<WorkoutStep> steps;
  final Duration elapsed;
  final bool isPaused;
  final int stepIndex;
  final Duration stepElapsed;
  final GpsStatus gps;

  /// Lines to draw. A pause starts a new line, so the gap is not counted.
  final List<List<GeoPoint>> route;
  final double distanceMeters;

  WorkoutStep? get step => steps.elementAtOrNull(stepIndex);

  /// The next exercise after the current step, if there is one.
  ExerciseStep? get nextExercise =>
      steps.skip(stepIndex + 1).whereType<ExerciseStep>().firstOrNull;

  int get setCount => steps.whereType<ExerciseStep>().length;

  bool get allStepsDone => steps.isNotEmpty && stepIndex >= steps.length;

  int get setsDone => steps.take(stepIndex).whereType<ExerciseStep>().length;

  /// Time left in a timed step, or null when the user counts repetitions.
  Duration? get stepLeft => switch (step?.length) {
    final length? => length - stepElapsed,
    null => null,
  };

  double get progress => steps.isEmpty
      ? elapsed.inSeconds / (workout.estimatedMinutes * 60)
      : stepIndex / steps.length;

  ActiveSession copyWith({
    Duration? elapsed,
    bool? isPaused,
    int? stepIndex,
    Duration? stepElapsed,
    GpsStatus? gps,
    List<List<GeoPoint>>? route,
    double? distanceMeters,
  }) => ActiveSession(
    workout: workout,
    startedAt: startedAt,
    steps: steps,
    elapsed: elapsed ?? this.elapsed,
    isPaused: isPaused ?? this.isPaused,
    stepIndex: stepIndex ?? this.stepIndex,
    stepElapsed: stepElapsed ?? this.stepElapsed,
    gps: gps ?? this.gps,
    route: route ?? this.route,
    distanceMeters: distanceMeters ?? this.distanceMeters,
  );
}

/// Null when no workout is running.
final activeSessionProvider =
    NotifierProvider<ActiveSessionNotifier, ActiveSession?>(
      ActiveSessionNotifier.new,
    );

class ActiveSessionNotifier extends Notifier<ActiveSession?> {
  Timer? _timer;
  StreamSubscription<GeoPoint>? _points;
  late DateTime _lastTick;

  DateTime _now() => ref.read(clockProvider)();

  @override
  ActiveSession? build() {
    ref.onDispose(_stopListening);
    return null;
  }

  void start(Workout workout) {
    _stopListening();
    _lastTick = _now();
    state = ActiveSession(
      workout: workout,
      startedAt: _lastTick,
      steps: switch (workout) {
        RoutineWorkout() => stepsFor(workout),
        OutdoorWorkout() => const [],
      },
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (workout is OutdoorWorkout) unawaited(startGps());
  }

  void pause() {
    _tick();
    state = state?.copyWith(isPaused: true);
  }

  void resume() {
    final session = state;
    if (session == null) return;
    _lastTick = _now();
    state = session.copyWith(isPaused: false, route: [...session.route, []]);
  }

  /// Ends the current set or rest and moves to the next step.
  void nextStep() {
    final session = state;
    if (session == null || session.allStepsDone) return;
    final next = session.copyWith(
      stepIndex: session.stepIndex + 1,
      stepElapsed: Duration.zero,
    );
    state = next.allStepsDone ? next.copyWith(isPaused: true) : next;
  }

  /// Also called again when the user turns location on during a workout.
  Future<void> startGps() async {
    final startedAt = state?.startedAt;
    state = state?.copyWith(gps: GpsStatus.searching);
    final ready = await ref.read(locationTrackerProvider).prepare();

    // The user may have stopped this workout while the phone was asking.
    if (!ref.mounted || state?.startedAt != startedAt) return;
    if (!ready) {
      state = state?.copyWith(gps: GpsStatus.unavailable);
      return;
    }
    await _points?.cancel();
    _points = ref
        .read(locationTrackerProvider)
        .points()
        .listen(
          _addPoint,
          onError: (_) => state = state?.copyWith(gps: GpsStatus.unavailable),
        );
  }

  /// Saves the workout and returns it, so no result is lost if the user
  /// closes the app on the summary screen.
  Future<WorkoutSession?> finish() async {
    if (state?.isPaused == false) _tick();
    final session = state;
    if (session == null) return null;
    _stopListening();

    final finished = WorkoutSession(
      id: session.startedAt.microsecondsSinceEpoch.toString(),
      workoutId: session.workout.id,
      workoutName: session.workout.name,
      startedAt: session.startedAt,
      duration: session.elapsed,
      calories: caloriesBurned(
        met: session.workout.met,
        weightKg: ref.read(profileProvider).value?.weightKg ?? 70,
        duration: session.elapsed,
      ),
      distanceMeters: session.distanceMeters.round(),
      setsDone: session.setsDone,
    );
    await ref.read(sessionsProvider.notifier).save(finished);
    state = null;
    return finished;
  }

  void discard() {
    _stopListening();
    state = null;
  }

  /// Adds the real time since the last tick. Android slows timers down in the
  /// background, so counting ticks would lose time.
  void _tick() {
    final session = state;
    if (session == null || session.isPaused) return;
    final now = _now();
    final passed = now.difference(_lastTick);
    _lastTick = now;

    final next = session.copyWith(
      elapsed: session.elapsed + passed,
      stepElapsed: session.stepElapsed + passed,
    );
    state = next;
    if (next.stepLeft case final left? when left <= Duration.zero) nextStep();
  }

  void _addPoint(GeoPoint point) {
    final session = state;
    if (session == null || session.isPaused) return;
    final lines = session.route.isEmpty ? [<GeoPoint>[]] : session.route;
    final line = lines.last;
    state = session.copyWith(
      gps: GpsStatus.tracking,
      route: [
        ...lines.take(lines.length - 1),
        [...line, point],
      ],
      distanceMeters:
          session.distanceMeters +
          (line.isEmpty ? 0 : metersBetween(line.last, point)),
    );
  }

  void _stopListening() {
    _timer?.cancel();
    _timer = null;
    unawaited(_points?.cancel());
    _points = null;
  }
}
