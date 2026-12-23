import 'package:stride_domain/stride_domain.dart';
import 'package:test/test.dart';

WorkoutSession sessionOn(DateTime day, {int minutes = 20}) => WorkoutSession(
  id: day.toIso8601String(),
  workoutId: 'w',
  workoutName: 'Test',
  startedAt: day,
  duration: Duration(minutes: minutes),
  calories: 100,
);

void main() {
  // A Wednesday.
  final today = DateTime(2026, 12, 23, 18);

  group('streak', () {
    test('is zero without workouts', () {
      expect(const ActivityHistory([]).streak(today), 0);
    });

    test('counts days in a row, including today', () {
      final history = ActivityHistory([
        sessionOn(DateTime(2026, 12, 23, 7)),
        sessionOn(DateTime(2026, 12, 22, 7)),
        sessionOn(DateTime(2026, 12, 21, 7)),
        sessionOn(DateTime(2026, 12, 19, 7)),
      ]);
      expect(history.streak(today), 3);
    });

    test('stays alive when today has no workout yet', () {
      final history = ActivityHistory([sessionOn(DateTime(2026, 12, 22, 7))]);
      expect(history.streak(today), 1);
    });

    test('two workouts on one day count once', () {
      final history = ActivityHistory([
        sessionOn(DateTime(2026, 12, 23, 7)),
        sessionOn(DateTime(2026, 12, 23, 17)),
      ]);
      expect(history.streak(today), 1);
    });
  });

  test('week totals run from Monday to Sunday', () {
    final history = ActivityHistory([
      sessionOn(DateTime(2026, 12, 20, 23, 59)), // Sunday before
      sessionOn(DateTime(2026, 12, 21)), // Monday
      sessionOn(DateTime(2026, 12, 27, 23)), // Sunday
      sessionOn(DateTime(2026, 12, 28)), // Monday after
    ]);
    expect(history.totalsInWeekOf(today).workouts, 2);
  });

  test('trend has one point per day or month and ends today', () {
    final history = ActivityHistory([sessionOn(today, minutes: 35)]);

    final week = history.trend(StatsRange.week, today);
    expect(week, hasLength(7));
    expect(week.last, (date: DateTime(2026, 12, 23), minutes: 35));

    expect(history.trend(StatsRange.month, today), hasLength(30));

    final year = history.trend(StatsRange.year, today);
    expect(year, hasLength(12));
    expect(year.first.date, DateTime(2026, 1));
    expect(year.last.minutes, 35);
  });
}
