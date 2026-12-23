import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// What Stride may ask for. All are optional: the app works without them.
enum DevicePermission { notifications, steps, location, camera }

enum PermissionResult {
  granted,
  denied,

  /// The phone will not ask again, so the user must open the settings.
  blocked,
}

abstract interface class PermissionService {
  Future<bool> isGranted(DevicePermission permission);
  Future<PermissionResult> request(DevicePermission permission);
  Future<void> openSettings();
}

class PhonePermissionService implements PermissionService {
  const PhonePermissionService();

  Permission _native(DevicePermission permission) => switch (permission) {
    DevicePermission.notifications => Permission.notification,
    DevicePermission.steps =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? Permission.sensors
          : Permission.activityRecognition,
    DevicePermission.location => Permission.locationWhenInUse,
    DevicePermission.camera => Permission.camera,
  };

  @override
  Future<bool> isGranted(DevicePermission permission) =>
      _native(permission).isGranted;

  @override
  Future<PermissionResult> request(DevicePermission permission) async {
    final status = await _native(permission).request();
    if (status.isGranted) return PermissionResult.granted;
    return status.isPermanentlyDenied
        ? PermissionResult.blocked
        : PermissionResult.denied;
  }

  @override
  Future<void> openSettings() => openAppSettings();
}

final permissionServiceProvider = Provider<PermissionService>(
  (ref) => const PhonePermissionService(),
);

/// Browsers have no step counter and cannot schedule reminders.
final availablePermissionsProvider = Provider<List<DevicePermission>>(
  (ref) => kIsWeb
      ? const [DevicePermission.location, DevicePermission.camera]
      : DevicePermission.values,
);

/// The permissions the user has already given.
final grantedPermissionsProvider =
    AsyncNotifierProvider<GrantedPermissions, Set<DevicePermission>>(
      GrantedPermissions.new,
    );

class GrantedPermissions extends AsyncNotifier<Set<DevicePermission>> {
  @override
  Future<Set<DevicePermission>> build() async {
    final service = ref.watch(permissionServiceProvider);
    return {
      for (final permission in ref.watch(availablePermissionsProvider))
        if (await service.isGranted(permission)) permission,
    };
  }

  Future<PermissionResult> request(DevicePermission permission) async {
    final result = await ref
        .read(permissionServiceProvider)
        .request(permission);
    if (result == PermissionResult.granted) {
      state = AsyncData({...?state.value, permission});
    }
    return result;
  }
}
