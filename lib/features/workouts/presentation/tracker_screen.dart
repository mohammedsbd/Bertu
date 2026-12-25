import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/stat_card.dart';
import 'active_session_notifier.dart';
import 'route_picture.dart';

/// The live workout: a clock, what to do now, and pause or next.
class TrackerScreen extends ConsumerWidget {
  const TrackerScreen({super.key});

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final session = ref.read(activeSessionProvider);
    if (session == null) return;
    final sure =
        session.allStepsDone ||
        await confirm(
          context,
          title: 'Finish this workout?',
          body: 'You have been active for ${session.elapsed.clock}.',
          confirmLabel: 'Finish',
          cancelLabel: 'Keep going',
        );
    if (!sure) return;
    final saved = await ref.read(activeSessionProvider.notifier).finish();
    if (!context.mounted || saved == null) return;
    // go, not push: Back must not return to a finished workout.
    context.go('/summary/${saved.id}');
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final sure = await confirm(
      context,
      title: 'Leave without saving?',
      body: 'This workout will not be added to your history.',
      confirmLabel: 'Leave',
      cancelLabel: 'Keep going',
      destructive: true,
    );
    if (!sure || !context.mounted) return;
    context.go('/workouts');
    ref.read(activeSessionProvider.notifier).discard();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A short buzz tells the user a rest or timed set is over.
    ref.listen(activeSessionProvider.select((s) => s?.stepIndex), (old, now) {
      if (old != null && now != null) {
        unawaited(HapticFeedback.mediumImpact());
      }
    });

    final session = ref.watch(activeSessionProvider);
    if (session == null) return const Scaffold();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave(context, ref));
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Leave workout',
            icon: const Icon(Icons.close),
            onPressed: () => _leave(context, ref),
          ),
          title: Text(session.workout.name),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: _Layout(
              clock: _Clock(session),
              card: switch (session.workout) {
                RoutineWorkout() => _StepCard(session),
                OutdoorWorkout() => _RouteCard(session),
              },
              numbers: _Numbers(session),
              progress: LinearProgressIndicator(
                value: session.progress.clamp(0, 1),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                semanticsLabel: 'Workout progress',
              ),
              controls: _Controls(
                session,
                onFinish: () => _finish(context, ref),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One column on a phone held upright, two when it is held sideways.
class _Layout extends StatelessWidget {
  const _Layout({
    required this.clock,
    required this.card,
    required this.numbers,
    required this.progress,
    required this.controls,
  });

  /// Below this height the column does not fit.
  static const _shortScreen = 440;

  final Widget clock;
  final Widget card;
  final Widget numbers;
  final Widget progress;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < _shortScreen) {
          return Row(
            spacing: AppSpacing.l,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: AppSpacing.m,
                    children: [clock, numbers],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  spacing: AppSpacing.m,
                  children: [
                    Expanded(child: SizedBox.expand(child: card)),
                    progress,
                    controls,
                  ],
                ),
              ),
            ],
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
              children: [
                clock,
                Expanded(child: card),
                numbers,
                progress,
                controls,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock(this.session);

  final ActiveSession session;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        FittedBox(
          child: Text(
            session.elapsed.clock,
            style: text.displayLarge?.copyWith(
              // Digits of equal width, so the clock does not wobble.
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(
          session.isPaused && !session.allStepsDone ? 'Paused' : 'Total time',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard(this.session);

  final ActiveSession session;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isRest = session.step is RestStep;
    final foreground = isRest ? colors.onPrimaryContainer : colors.onSurface;
    // Big enough to read with the phone on the floor.
    final bigNumber = switch (session.step) {
      ExerciseStep(:final exercise) when exercise.reps != null =>
        '${exercise.reps} reps',
      null => null,
      _ => session.stepLeft?.clock,
    };
    final (title, hint) = switch (session.step) {
      ExerciseStep(:final exercise) => (exercise.name, exercise.tip),
      RestStep() => ('Rest', 'Next: ${session.nextExercise?.exercise.name}'),
      null => ('All sets done', 'Nice work. Finish to save your workout.'),
    };

    return AnimatedSwitcher(
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
      ),
      child: Card(
        key: ValueKey(session.stepIndex),
        color: isRest ? colors.primaryContainer : null,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              spacing: AppSpacing.s,
              children: [
                Text(
                  title,
                  style: text.headlineSmall?.copyWith(color: foreground),
                  textAlign: TextAlign.center,
                ),
                if (bigNumber != null)
                  FittedBox(
                    child: Text(
                      bigNumber,
                      style: text.displayMedium?.copyWith(color: foreground),
                    ),
                  ),
                Text(
                  hint,
                  style: TextStyle(color: foreground),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteCard extends ConsumerWidget {
  const _RouteCard(this.session);

  final ActiveSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: switch (session.gps) {
        GpsStatus.tracking => RoutePicture(session.route),
        GpsStatus.unavailable => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.m,
              children: [
                const Text(
                  'Location is off, so we cannot measure distance. '
                  'Your time still counts.',
                  textAlign: TextAlign.center,
                ),
                OutlinedButton(
                  onPressed: ref.read(activeSessionProvider.notifier).startGps,
                  child: const Text('Try location again'),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: Text('Finding your location…')),
      },
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers(this.session);

  final ActiveSession session;

  @override
  Widget build(BuildContext context) {
    if (session.workout is OutdoorWorkout) {
      return StatRow(
        children: [
          StatCard(label: 'Distance', value: session.distanceMeters.round().km),
          StatCard(
            label: 'Pace per km',
            value: paceText(session.elapsed, session.distanceMeters),
          ),
        ],
      );
    }
    // During a rest, show the set that comes next.
    final set = switch (session.step) {
      final ExerciseStep step => step,
      _ => session.nextExercise,
    };
    return StatRow(
      children: [
        if (set != null)
          StatCard(
            label: session.step is RestStep ? 'Next set' : 'Set',
            value: '${set.setNumber} of ${set.exercise.sets}',
          ),
        StatCard(
          label: 'All sets done',
          value: '${session.setsDone} of ${session.setCount}',
        ),
      ],
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls(this.session, {required this.onFinish});

  final ActiveSession session;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(activeSessionProvider.notifier);
    if (session.allStepsDone) {
      return FilledButton(onPressed: onFinish, child: const Text('Finish'));
    }

    final (secondLabel, secondAction) = session.isPaused
        ? ('Finish', onFinish)
        : ('Pause', notifier.pause);
    final (mainLabel, mainAction) = switch (session.step) {
      _ when session.isPaused => ('Resume', notifier.resume),
      RestStep() => ('Skip rest', notifier.nextStep),
      ExerciseStep() => ('Set done', notifier.nextStep),
      null => ('Finish', onFinish),
    };

    return Row(
      spacing: AppSpacing.m,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: secondAction,
            child: Text(secondLabel),
          ),
        ),
        Expanded(
          child: FilledButton(onPressed: mainAction, child: Text(mainLabel)),
        ),
      ],
    );
  }
}
