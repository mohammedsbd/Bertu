import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/number_stepper.dart';
import 'onboarding_notifier.dart';
import 'onboarding_scaffold.dart';

class YourGoalScreen extends ConsumerWidget {
  const YourGoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final targets = answers.targets;
    final text = Theme.of(context).textTheme;

    Widget goalCard(FitnessGoal goal) => Expanded(
      child: _GoalCard(
        goal: goal,
        selected: goal == answers.goal,
        onTap: () => notifier.setGoal(goal),
      ),
    );

    return OnboardingScaffold(
      title: 'Your goal',
      step: 2,
      buttonLabel: 'Continue',
      onNext: () => context.push('/onboarding/permissions'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Row(
            spacing: AppSpacing.s,
            children: [
              goalCard(FitnessGoal.loseWeight),
              goalCard(FitnessGoal.buildMuscle),
            ],
          ),
          Row(
            spacing: AppSpacing.s,
            children: [
              goalCard(FitnessGoal.getFitter),
              goalCard(FitnessGoal.stayActive),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Text('Each day', style: text.titleMedium),
          NumberStepper(
            label: 'Active minutes',
            value: targets.activeMinutes,
            step: 5,
            min: 5,
            max: 180,
            format: (value) => '$value min',
            onChanged: (value) =>
                notifier.setTargets(targets.copyWith(activeMinutes: value)),
          ),
          NumberStepper(
            label: 'Steps',
            value: targets.steps,
            step: 500,
            min: 1000,
            max: 30000,
            format: (value) => value.grouped,
            onChanged: (value) =>
                notifier.setTargets(targets.copyWith(steps: value)),
          ),
          const SizedBox(height: AppSpacing.s),
          Text('Workouts each week', style: text.titleMedium),
          Wrap(
            spacing: AppSpacing.s,
            children: [
              for (var days = 2; days <= 6; days++)
                ChoiceChip(
                  label: Text('$days'),
                  selected: days == targets.workoutsPerWeek,
                  onSelected: (_) => notifier.setTargets(
                    targets.copyWith(workoutsPerWeek: days),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  final FitnessGoal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, label) = switch (goal) {
      FitnessGoal.loseWeight => (Icons.monitor_weight_outlined, 'Lose weight'),
      FitnessGoal.buildMuscle => (Icons.fitness_center, 'Build muscle'),
      FitnessGoal.getFitter => (Icons.directions_run, 'Get fitter'),
      FitnessGoal.stayActive => (Icons.self_improvement, 'Stay active'),
    };
    return Semantics(
      selected: selected,
      button: true,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.m,
              children: [
                Icon(icon, color: selected ? colors.primary : null),
                Text(label, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
