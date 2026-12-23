import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride/app/app.dart';
import 'package:stride/app/app_stage.dart';
import 'package:stride/core/clock.dart';
import 'package:stride/core/permissions/device_permission.dart';
import 'package:stride/core/storage/key_value_store.dart';
import 'package:stride/features/workouts/data/location_tracker.dart';
import 'package:stride_domain/stride_domain.dart';

/// Keeps data in memory instead of on the phone.
class MemoryStore implements KeyValueStore {
  final values = <String, String>{};

  @override
  Iterable<String> get keys => values.keys;
  @override
  String? read(String key) => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Grants whatever is asked for.
class FakePermissionService implements PermissionService {
  @override
  Future<bool> isGranted(DevicePermission permission) async => false;
  @override
  Future<PermissionResult> request(DevicePermission permission) async =>
      PermissionResult.granted;
  @override
  Future<void> openSettings() async {}
}

class FakeLocationTracker implements LocationTracker {
  FakeLocationTracker({this.isReady = true, this.route = const []});

  final bool isReady;
  final List<GeoPoint> route;

  @override
  Future<bool> prepare() async => isReady;
  @override
  Stream<GeoPoint> points() => Stream.fromIterable(route);
}

/// A Wednesday afternoon.
final testNow = DateTime(2026, 12, 23, 15);

final testProfile = Profile(
  gender: Gender.female,
  age: 21,
  heightCm: 165,
  weightKg: 60,
  goal: FitnessGoal.buildMuscle,
  targets: Targets.suggestedFor(FitnessGoal.buildMuscle),
);

List<Override> testOverrides({
  KeyValueStore? store,
  LocationTracker? location,
  DateTime Function()? clock,
}) => [
  keyValueStoreProvider.overrideWithValue(store ?? MemoryStore()),
  permissionServiceProvider.overrideWithValue(FakePermissionService()),
  locationTrackerProvider.overrideWithValue(location ?? FakeLocationTracker()),
  clockProvider.overrideWithValue(clock ?? () => testNow),
  splashTimeProvider.overrideWithValue(Duration.zero),
];

extension AppTester on WidgetTester {
  /// Opens the app in a window of [size].
  Future<void> openApp({
    KeyValueStore? store,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
    await pumpWidget(
      ProviderScope(
        overrides: testOverrides(store: store),
        child: const StrideApp(),
      ),
    );
    await settle();
  }

  Future<void> tapText(String text) async {
    await ensureVisible(find.text(text).last);
    await pump();
    await tap(find.text(text).last);
    await settle();
  }

  /// For words that are also in the title of the screen.
  Future<void> tapButton(String text) async {
    final button = find.descendant(
      of: find.bySubtype<ButtonStyleButton>(),
      matching: find.text(text),
    );
    await ensureVisible(button);
    await pump();
    await tap(button);
    await settle();
  }

  /// Like pumpAndSettle, but works with the clock of a running workout.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }
}
