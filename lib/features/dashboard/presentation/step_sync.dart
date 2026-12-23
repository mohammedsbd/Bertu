import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../core/clock.dart';
import '../../../core/permissions/device_permission.dart';
import '../../auth/presentation/auth_notifier.dart';
import '../data/step_sensor.dart';
import 'day_log_notifier.dart';

/// Adds steps from the phone's sensor to today's log while the app is open.
///
/// The sensor keeps counting when Stride is closed, so the missing steps are
/// added the next time the app opens.
final stepSyncProvider = Provider<void>((ref) {
  final allowed = ref.watch(
    grantedPermissionsProvider.select(
      (granted) => granted.value?.contains(DevicePermission.steps) ?? false,
    ),
  );
  if (!allowed) return;

  final store = ref.watch(userStoreProvider);
  final now = ref.watch(clockProvider);

  Future<void> onReading(int sensorTotal) async {
    final current = (sensorTotal: sensorTotal, at: now());
    final previous = switch (store.read('stepReading')) {
      {'sensorTotal': int total, 'at': String at} => (
        sensorTotal: total,
        at: DateTime.parse(at),
      ),
      _ => null,
    };
    unawaited(
      store.write('stepReading', {
        'sensorTotal': current.sensorTotal,
        'at': current.at.toIso8601String(),
      }),
    );
    final steps = newSteps(previous: previous, current: current);
    if (steps > 0) {
      await ref.read(dayLogsProvider.notifier).addSteps(current.at, steps);
    }
  }

  final subscription = ref
      .watch(stepSensorProvider)()
      // Some phones have no step sensor. Steps can still be added by hand.
      .listen(onReading, onError: (_) {});
  ref.onDispose(subscription.cancel);
});
