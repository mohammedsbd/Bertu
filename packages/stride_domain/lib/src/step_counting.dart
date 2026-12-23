import 'dates.dart';

/// The last value read from the phone's step sensor.
typedef StepReading = ({int sensorTotal, DateTime at});

/// How many new steps to add to today.
///
/// The sensor only reports a running total since the phone started, so new
/// steps are the difference between two readings.
int newSteps({required StepReading? previous, required StepReading current}) {
  if (previous == null) return 0;

  // After a gap of several days we cannot know which day the steps belong to.
  final yesterday = current.at.addDays(-1);
  if (previous.at.dateOnly.isBefore(yesterday)) return 0;

  final difference = current.sensorTotal - previous.sensorTotal;
  // A smaller total means the phone restarted and counts from zero again.
  return difference >= 0 ? difference : current.sensorTotal;
}
