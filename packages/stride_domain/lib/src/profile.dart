enum Gender { female, male, other }

enum FitnessGoal { loseWeight, buildMuscle, getFitter, stayActive }

/// What the user wants to reach each day and week.
class Targets {
  const Targets({
    required this.activeMinutes,
    required this.steps,
    required this.waterGlasses,
    required this.workoutsPerWeek,
  });

  /// A sensible starting point, so the user can accept it instead of guessing.
  factory Targets.suggestedFor(FitnessGoal goal) => switch (goal) {
    FitnessGoal.loseWeight => const Targets(
      activeMinutes: 40,
      steps: 10000,
      waterGlasses: 8,
      workoutsPerWeek: 4,
    ),
    FitnessGoal.buildMuscle => const Targets(
      activeMinutes: 45,
      steps: 7000,
      waterGlasses: 10,
      workoutsPerWeek: 4,
    ),
    FitnessGoal.getFitter => const Targets(
      activeMinutes: 30,
      steps: 8000,
      waterGlasses: 8,
      workoutsPerWeek: 3,
    ),
    FitnessGoal.stayActive => const Targets(
      activeMinutes: 20,
      steps: 6000,
      waterGlasses: 8,
      workoutsPerWeek: 2,
    ),
  };

  factory Targets.fromJson(Map<String, dynamic> json) => Targets(
    activeMinutes: json['activeMinutes'] as int,
    steps: json['steps'] as int,
    waterGlasses: json['waterGlasses'] as int,
    workoutsPerWeek: json['workoutsPerWeek'] as int,
  );

  final int activeMinutes;
  final int steps;
  final int waterGlasses;
  final int workoutsPerWeek;

  Targets copyWith({
    int? activeMinutes,
    int? steps,
    int? waterGlasses,
    int? workoutsPerWeek,
  }) => Targets(
    activeMinutes: activeMinutes ?? this.activeMinutes,
    steps: steps ?? this.steps,
    waterGlasses: waterGlasses ?? this.waterGlasses,
    workoutsPerWeek: workoutsPerWeek ?? this.workoutsPerWeek,
  );

  Map<String, dynamic> toJson() => {
    'activeMinutes': activeMinutes,
    'steps': steps,
    'waterGlasses': waterGlasses,
    'workoutsPerWeek': workoutsPerWeek,
  };
}

class Profile {
  const Profile({
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    required this.targets,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    gender: Gender.values.byName(json['gender'] as String),
    age: json['age'] as int,
    heightCm: json['heightCm'] as int,
    weightKg: (json['weightKg'] as num).toDouble(),
    goal: FitnessGoal.values.byName(json['goal'] as String),
    targets: Targets.fromJson(json['targets'] as Map<String, dynamic>),
  );

  final Gender gender;
  final int age;
  final int heightCm;
  final double weightKg;
  final FitnessGoal goal;
  final Targets targets;

  Profile copyWith({
    Gender? gender,
    int? age,
    int? heightCm,
    double? weightKg,
    FitnessGoal? goal,
    Targets? targets,
  }) => Profile(
    gender: gender ?? this.gender,
    age: age ?? this.age,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    goal: goal ?? this.goal,
    targets: targets ?? this.targets,
  );

  Map<String, dynamic> toJson() => {
    'gender': gender.name,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'goal': goal.name,
    'targets': targets.toJson(),
  };
}
