import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../core/clock.dart';
import '../../dashboard/presentation/day_log_notifier.dart';
import '../../profile/presentation/preferences_notifier.dart';
import '../../workouts/presentation/workout_providers.dart';

final statsRangeProvider = NotifierProvider<StatsRangeNotifier, StatsRange>(
  StatsRangeNotifier.new,
);

class StatsRangeNotifier extends Notifier<StatsRange> {
  @override
  StatsRange build() => StatsRange.week;

  void choose(StatsRange range) => state = range;
}

typedef StatsSummary = ({List<TrendPoint> trend, ActivityTotals totals});

/// Trend and totals for the chosen range.
final statsSummaryProvider = Provider<StatsSummary>((ref) {
  final today = ref.watch(todayProvider);
  final range = ref.watch(statsRangeProvider);
  final history = ref.watch(historyProvider);
  return (
    trend: history.trend(range, today),
    totals: history.totals(history.startOf(range, today), today.addDays(1)),
  );
});

typedef WeightPoint = ({DateTime date, double kg});

/// Weights recorded in the chosen range, oldest first.
final weightTrendProvider = Provider<List<WeightPoint>>((ref) {
  final today = ref.watch(todayProvider);
  final start = ref
      .watch(historyProvider)
      .startOf(ref.watch(statsRangeProvider), today);
  final logs = ref.watch(dayLogsProvider).value ?? const {};
  return [
    for (final log in logs.values)
      if (log.weightKg case final kg? when !log.day.isBefore(start))
        (date: log.day, kg: kg),
  ]..sort((a, b) => a.date.compareTo(b.date));
});

final milestoneProvider = Provider<MilestoneProgress>(
  (ref) => milestoneProgress(ref.watch(historyProvider).sessions.length),
);

/// A milestone the user reached but has not seen yet, or null.
final newMilestoneProvider = Provider<int?>((ref) {
  final reached = ref.watch(milestoneProvider).reached ?? 0;
  final seen = ref.watch(
    preferencesProvider.select((p) => p.celebratedMilestone),
  );
  return reached > seen ? reached : null;
});
