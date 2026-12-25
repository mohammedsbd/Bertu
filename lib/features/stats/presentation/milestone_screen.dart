import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/centered_page.dart';
import '../../../core/widgets/progress_rings.dart';
import '../../../core/widgets/stat_card.dart';
import '../../profile/presentation/preferences_notifier.dart';
import '../../workouts/presentation/workout_providers.dart';
import 'stats_providers.dart';

/// Celebrates a milestone once, then offers to set the next goal.
class MilestoneScreen extends ConsumerWidget {
  const MilestoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestone = ref.watch(milestoneProvider).reached ?? 0;
    final history = ref.watch(historyProvider);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    void markSeen() => ref
        .read(preferencesProvider.notifier)
        .change((p) => p.copyWith(celebratedMilestone: milestone));

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) markSeen();
      },
      child: Scaffold(
        body: CenteredPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(child: _Confetti()),
                    ProgressRings(
                      size: 180,
                      strokeWidth: 16,
                      rings: [(value: 1, color: colors.primaryContainer)],
                      child: Text('$milestone', style: text.displayMedium),
                    ),
                  ],
                ),
              ),
              Text(
                milestone == 1 ? 'First workout done' : '$milestone workouts',
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const Text(
                'You keep showing up. That is the hard part.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.l),
              StatRow(
                children: [
                  StatCard(
                    label: 'Streak',
                    value: history
                        .streak(ref.watch(todayProvider))
                        .counted('day'),
                  ),
                  StatCard(
                    label: 'Active in total',
                    value:
                        '${history.sessions.fold(0, (sum, s) => sum + s.duration.inMinutes).grouped} min',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              FilledButton(
                onPressed: () {
                  markSeen();
                  context.pushReplacement('/profile/goals');
                },
                child: const Text('Set your next goal'),
              ),
              const SizedBox(height: AppSpacing.s),
              OutlinedButton(
                onPressed: () {
                  markSeen();
                  context.go('/home');
                },
                child: const Text('Back to dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dots that move out from the centre once and stay there.
class _Confetti extends StatelessWidget {
  const _Confetti();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder(
        tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        builder: (_, progress, _) => CustomPaint(
          painter: _ConfettiPainter(progress, [
            colors.primary,
            colors.tertiary,
            colors.outlineVariant,
          ]),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.progress, this.colors);

  static const _count = 24;

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    // The same seed every time, so the dots do not jump between frames.
    final random = Random(7);
    final center = size.center(Offset.zero);
    for (var i = 0; i < _count; i++) {
      final angle = 2 * pi * (i + random.nextDouble()) / _count;
      final distance = 105 + random.nextDouble() * 35;
      canvas.drawCircle(
        center + Offset.fromDirection(angle, distance * progress),
        2 + random.nextDouble() * 3,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.progress != progress || old.colors != colors;
}
