import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/centered_page.dart';
import '../../../core/widgets/number_stepper.dart';
import 'profile_notifier.dart';

/// Change the daily and weekly targets. Opens from Profile, and after a
/// milestone to set the next goal.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  // A local copy, so nothing changes until the user taps Save.
  late var _targets = ref.read(targetsProvider);

  Future<void> _save() async {
    await ref.read(profileProvider.notifier).saveTargets(_targets);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Goals saved')));
    context.canPop() ? context.pop() : context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      body: CenteredPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            NumberStepper(
              label: 'Active minutes a day',
              value: _targets.activeMinutes,
              step: 5,
              min: 5,
              max: 180,
              format: (value) => '$value min',
              onChanged: (value) => setState(
                () => _targets = _targets.copyWith(activeMinutes: value),
              ),
            ),
            NumberStepper(
              label: 'Steps a day',
              value: _targets.steps,
              step: 500,
              min: 1000,
              max: 30000,
              format: (value) => value.grouped,
              onChanged: (value) =>
                  setState(() => _targets = _targets.copyWith(steps: value)),
            ),
            NumberStepper(
              label: 'Water a day',
              value: _targets.waterGlasses,
              step: 1,
              min: 1,
              max: 20,
              format: (value) => value == 1 ? '1 glass' : '$value glasses',
              onChanged: (value) => setState(
                () => _targets = _targets.copyWith(waterGlasses: value),
              ),
            ),
            NumberStepper(
              label: 'Workouts a week',
              value: _targets.workoutsPerWeek,
              step: 1,
              min: 1,
              max: 14,
              onChanged: (value) => setState(
                () => _targets = _targets.copyWith(workoutsPerWeek: value),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            FilledButton(onPressed: _save, child: const Text('Save goals')),
          ],
        ),
      ),
    );
  }
}
