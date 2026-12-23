import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../profile/presentation/body_details_form.dart';
import '../../profile/presentation/profile_notifier.dart';

/// The answers so far. They become a [Profile] on the last step.
class OnboardingAnswers {
  const OnboardingAnswers({
    this.body,
    required this.goal,
    required this.targets,
  });

  final BodyDetails? body;
  final FitnessGoal goal;
  final Targets targets;

  OnboardingAnswers copyWith({
    BodyDetails? body,
    FitnessGoal? goal,
    Targets? targets,
  }) => OnboardingAnswers(
    body: body ?? this.body,
    goal: goal ?? this.goal,
    targets: targets ?? this.targets,
  );
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingAnswers>(
      OnboardingNotifier.new,
    );

class OnboardingNotifier extends Notifier<OnboardingAnswers> {
  @override
  OnboardingAnswers build() => OnboardingAnswers(
    goal: FitnessGoal.getFitter,
    targets: Targets.suggestedFor(FitnessGoal.getFitter),
  );

  void setBody(BodyDetails body) => state = state.copyWith(body: body);

  /// Choosing a goal also fills in targets that fit it.
  void setGoal(FitnessGoal goal) =>
      state = state.copyWith(goal: goal, targets: Targets.suggestedFor(goal));

  void setTargets(Targets targets) => state = state.copyWith(targets: targets);

  /// Saves the profile. The router then opens the dashboard.
  Future<void> finish() async {
    final body = state.body;
    if (body == null) return;
    await ref
        .read(profileProvider.notifier)
        .save(
          Profile(
            gender: body.gender,
            age: body.age,
            heightCm: body.heightCm,
            weightKg: body.weightKg,
            goal: state.goal,
            targets: state.targets,
          ),
        );
    ref.invalidateSelf();
  }
}
