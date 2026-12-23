import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/permissions/device_permission.dart';
import '../../../core/reminders/reminder_service.dart';
import '../../auth/presentation/auth_notifier.dart';
import 'preferences_notifier.dart';

/// Keeps the phone's scheduled reminder equal to the user's choice.
final reminderSyncProvider = Provider<void>((ref) {
  final permissions = ref.watch(grantedPermissionsProvider).value;
  final isAllowed =
      permissions?.contains(DevicePermission.notifications) ?? false;
  if (!isAllowed) return;

  final service = ref.watch(reminderServiceProvider);
  final isSignedIn = ref.watch(authProvider).value != null;
  if (!isSignedIn) {
    unawaited(service.cancel());
    return;
  }

  final (isOn, time) = ref.watch(
    preferencesProvider.select((p) => (p.reminderOn, p.reminderTime)),
  );
  unawaited(
    isOn
        ? service.scheduleDaily(hour: time.hour, minute: time.minute)
        : service.cancel(),
  );
});
