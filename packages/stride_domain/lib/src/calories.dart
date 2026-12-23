import 'profile.dart';

/// Estimated energy for an activity: MET × body weight × hours.
///
/// MET compares an activity with sitting still. Walking is about 3.5,
/// running about 9.
int caloriesBurned({
  required double met,
  required double weightKg,
  required Duration duration,
}) => (met * weightKg * duration.inSeconds / 3600).round();

/// Estimated energy the body uses in a day at rest (Mifflin-St Jeor).
int restingCalories(Profile profile) {
  final base =
      10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age;
  final offset = switch (profile.gender) {
    Gender.male => 5,
    Gender.female => -161,
    // The formula only covers two groups, so use the middle of both.
    Gender.other => -78,
  };
  return (base + offset).round();
}
