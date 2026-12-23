import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../auth/presentation/auth_notifier.dart';
import '../data/local_day_log_repository.dart';

final dayLogRepositoryProvider = Provider<DayLogRepository>(
  (ref) => LocalDayLogRepository(ref.watch(userStoreProvider)),
);

/// What the user recorded, by day.
final dayLogsProvider =
    AsyncNotifierProvider<DayLogNotifier, Map<DateTime, DayLog>>(
      DayLogNotifier.new,
    );

class DayLogNotifier extends AsyncNotifier<Map<DateTime, DayLog>> {
  @override
  Future<Map<DateTime, DayLog>> build() async {
    final logs = await ref.watch(dayLogRepositoryProvider).all();
    return {for (final log in logs) log.day: log};
  }

  /// Changes one day. The screen updates first, then the phone saves it.
  Future<void> change(DateTime day, DayLog Function(DayLog log) edit) async {
    await future;
    // Read after waiting, so two quick changes do not overwrite each other.
    final logs = state.requireValue;
    final changed = edit(logs[day.dateOnly] ?? DayLog(day: day));
    state = AsyncData({...logs, changed.day: changed});
    await ref.read(dayLogRepositoryProvider).save(changed);
  }

  Future<void> addWater(DateTime day, int glasses) => change(
    day,
    (log) =>
        log.copyWith(waterGlasses: (log.waterGlasses + glasses).clamp(0, 30)),
  );

  Future<void> addSteps(DateTime day, int steps) =>
      change(day, (log) => log.copyWith(steps: log.steps + steps));
}

final dayLogProvider = Provider.family<DayLog, DateTime>(
  (ref, day) =>
      ref.watch(dayLogsProvider).value?[day.dateOnly] ?? DayLog(day: day),
);
