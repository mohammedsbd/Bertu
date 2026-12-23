import 'dates.dart';
import 'workout_session.dart';

enum StatsRange { week, month, year }

/// Active minutes for one day, or for one month in the year view.
typedef TrendPoint = ({DateTime date, int minutes});

typedef ActivityTotals = ({
  int workouts,
  int minutes,
  int calories,
  int distanceMeters,
});

/// Answers questions about a list of finished workouts.
class ActivityHistory {
  const ActivityHistory(this.sessions);

  final List<WorkoutSession> sessions;

  /// Totals from [from] up to, but not including, [until].
  ActivityTotals totals(DateTime from, DateTime until) => sessions
      .where((s) => !s.startedAt.isBefore(from) && s.startedAt.isBefore(until))
      .fold(
        (workouts: 0, minutes: 0, calories: 0, distanceMeters: 0),
        (sum, s) => (
          workouts: sum.workouts + 1,
          minutes: sum.minutes + s.duration.inMinutes,
          calories: sum.calories + s.calories,
          distanceMeters: sum.distanceMeters + s.distanceMeters,
        ),
      );

  ActivityTotals totalsOn(DateTime day) => totals(day.dateOnly, day.addDays(1));

  ActivityTotals totalsInWeekOf(DateTime day) =>
      totals(day.weekStart, day.weekStart.addDays(7));

  Set<DateTime> get activeDays => {
    for (final s in sessions) s.startedAt.dateOnly,
  };

  /// Days in a row with a workout. A streak stays alive until the end of
  /// today, so the user still has time to continue it.
  int streak(DateTime today) {
    final days = activeDays;
    var day = days.contains(today.dateOnly)
        ? today.dateOnly
        : today.addDays(-1);
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = day.addDays(-1);
    }
    return count;
  }

  /// The first moment covered by [range] when it ends on [today].
  DateTime startOf(StatsRange range, DateTime today) => switch (range) {
    StatsRange.week => today.addDays(-6),
    StatsRange.month => today.addDays(-29),
    StatsRange.year => DateTime(today.year, today.month - 11),
  };

  List<TrendPoint> trend(StatsRange range, DateTime today) {
    final start = startOf(range, today);
    return switch (range) {
      StatsRange.week => _daily(start, 7),
      StatsRange.month => _daily(start, 30),
      StatsRange.year => [
        for (var i = 0; i < 12; i++)
          (
            date: DateTime(start.year, start.month + i),
            minutes: totals(
              DateTime(start.year, start.month + i),
              DateTime(start.year, start.month + i + 1),
            ).minutes,
          ),
      ],
    };
  }

  List<TrendPoint> weekOf(DateTime day) => _daily(day.weekStart, 7);

  List<TrendPoint> _daily(DateTime start, int days) => [
    for (var i = 0; i < days; i++)
      (date: start.addDays(i), minutes: totalsOn(start.addDays(i)).minutes),
  ];
}
