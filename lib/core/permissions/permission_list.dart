import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';
import 'device_permission.dart';

/// One switch per permission, each with the reason we ask.
/// Used in onboarding and later in Profile.
class PermissionList extends ConsumerStatefulWidget {
  const PermissionList({super.key});

  @override
  ConsumerState<PermissionList> createState() => _PermissionListState();
}

class _PermissionListState extends ConsumerState<PermissionList> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The user may come back from the phone settings with a new answer.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(grantedPermissionsProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _toggle(DevicePermission permission, bool turnOn) async {
    // Only the phone settings can take a permission away again.
    if (!turnOn) return ref.read(permissionServiceProvider).openSettings();

    final result = await ref
        .read(grantedPermissionsProvider.notifier)
        .request(permission);
    if (!mounted || result != PermissionResult.blocked) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('This is turned off in your phone settings.'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: ref.read(permissionServiceProvider).openSettings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final granted = ref.watch(grantedPermissionsProvider).value ?? const {};
    return Column(
      spacing: AppSpacing.s,
      children: [
        for (final permission in ref.watch(availablePermissionsProvider))
          Card(
            child: SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s,
              ),
              title: Text(permission.title),
              subtitle: Text(permission.reason),
              value: granted.contains(permission),
              onChanged: (turnOn) => _toggle(permission, turnOn),
            ),
          ),
      ],
    );
  }
}

extension on DevicePermission {
  String get title => switch (this) {
    DevicePermission.notifications => 'Reminders',
    DevicePermission.steps => 'Step counter',
    DevicePermission.location => 'Location',
    DevicePermission.camera => 'Camera',
  };

  String get reason => switch (this) {
    DevicePermission.notifications => 'One reminder a day, at a time you pick',
    DevicePermission.steps => 'Counts your steps with the phone’s sensor',
    DevicePermission.location => 'Measures distance on walks, runs and rides',
    DevicePermission.camera => 'Adds progress photos to your day',
  };
}
