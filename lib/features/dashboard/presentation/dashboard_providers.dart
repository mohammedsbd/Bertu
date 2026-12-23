import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../core/clock.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../../workouts/presentation/workout_providers.dart';
import 'day_log_notifier.dart';

/// The day shown on the dashboard. Starts on today.
final selectedDayProvider = NotifierProvider<SelectedDay, DateTime>(
  SelectedDay.new,
);

class SelectedDay extends Notifier<DateTime> {
  @override
  DateTime build() => ref.watch(todayProvider);

  void select(DateTime day) => state = day.dateOnly;
}

typedef DaySummary = ({DayLog log, ActivityTotals activity, Targets targets});

/// Everything the dashboard shows about the selected day.
final daySummaryProvider = Provider<DaySummary>((ref) {
  final day = ref.watch(selectedDayProvider);
  return (
    log: ref.watch(dayLogProvider(day)),
    activity: ref.watch(historyProvider).totalsOn(day),
    targets: ref.watch(targetsProvider),
  );
});
