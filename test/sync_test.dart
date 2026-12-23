import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride/core/permissions/device_permission.dart';
import 'package:stride/features/auth/presentation/auth_notifier.dart';
import 'package:stride/features/dashboard/presentation/day_log_notifier.dart';
import 'package:stride/features/dashboard/presentation/step_sync.dart';
import 'package:stride/features/profile/presentation/preferences_notifier.dart';
import 'package:stride/features/profile/presentation/reminder_sync.dart';

import 'helpers.dart';

void main() {
  test('new steps from the sensor are added to today', () async {
    final sensor = StreamController<int>();
    final container = ProviderContainer(
      overrides: testOverrides(
        store: await readyStore(),
        steps: () => sensor.stream,
      ),
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    container.listen(stepSyncProvider, (_, _) {});

    // Nothing is counted before the user allows it.
    expect(sensor.hasListener, isFalse);
    await container.read(grantedPermissionsProvider.future);
    await container
        .read(grantedPermissionsProvider.notifier)
        .request(DevicePermission.steps);
    await pumpEventQueue();

    [1000, 1040, 1100].forEach(sensor.add);
    await pumpEventQueue();

    expect(container.read(dayLogProvider(testNow)).steps, 100);
  });

  test('the reminder follows the permission and the preference', () async {
    final reminders = FakeReminderService();
    final container = ProviderContainer(
      overrides: testOverrides(store: await readyStore(), reminders: reminders),
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    container.listen(reminderSyncProvider, (_, _) {});
    await container.read(grantedPermissionsProvider.future);
    await pumpEventQueue();
    expect(reminders.scheduled, isNull);

    await container
        .read(grantedPermissionsProvider.notifier)
        .request(DevicePermission.notifications);
    await pumpEventQueue();
    expect(reminders.scheduled, (hour: 18, minute: 0));

    final preferences = container.read(preferencesProvider.notifier);
    preferences.change(
      (p) => p.copyWith(reminderTime: const TimeOfDay(hour: 7, minute: 30)),
    );
    await pumpEventQueue();
    expect(reminders.scheduled, (hour: 7, minute: 30));

    preferences.change((p) => p.copyWith(reminderOn: false));
    await pumpEventQueue();
    expect(reminders.scheduled, isNull);

    preferences.change((p) => p.copyWith(reminderOn: true));
    await pumpEventQueue();
    expect(reminders.scheduled, isNotNull);
    await container.read(authProvider.notifier).logOut();
    await pumpEventQueue();
    expect(reminders.scheduled, isNull);
  });
}
