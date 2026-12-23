import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride/app/app.dart';
import 'package:stride/app/app_stage.dart';
import 'package:stride/core/clock.dart';
import 'package:stride/core/permissions/device_permission.dart';
import 'package:stride/core/storage/key_value_store.dart';
import 'package:stride/core/reminders/reminder_service.dart';
import 'package:stride/core/storage/user_store.dart';
import 'package:stride/features/auth/data/local_auth_repository.dart';
import 'package:stride/features/dashboard/data/hive_photo_repository.dart';
import 'package:stride/features/dashboard/data/step_sensor.dart';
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

class FakeReminderService implements ReminderService {
  /// The scheduled time, or null when there is no reminder.
  ({int hour, int minute})? scheduled;

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async =>
      scheduled = (hour: hour, minute: minute);
  @override
  Future<void> cancel() async => scheduled = null;
}

class FakePhotoRepository implements PhotoRepository {
  final photos = <String, Uint8List>{};

  @override
  Future<String> save(Uint8List bytes) async {
    final id = 'photo-${photos.length}';
    photos[id] = bytes;
    return id;
  }

  @override
  Future<Uint8List?> load(String id) async => photos[id];
  @override
  Future<void> delete(String id) async => photos.remove(id);
  @override
  Future<void> deleteAll() async => photos.clear();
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
  ReminderService? reminders,
  Stream<int> Function()? steps,
  DateTime Function()? clock,
}) => [
  keyValueStoreProvider.overrideWithValue(store ?? MemoryStore()),
  permissionServiceProvider.overrideWithValue(FakePermissionService()),
  locationTrackerProvider.overrideWithValue(location ?? FakeLocationTracker()),
  clockProvider.overrideWithValue(clock ?? () => testNow),
  photoRepositoryProvider.overrideWithValue(FakePhotoRepository()),
  reminderServiceProvider.overrideWithValue(reminders ?? FakeReminderService()),
  stepSensorProvider.overrideWithValue(steps ?? () => const Stream.empty()),
  splashTimeProvider.overrideWithValue(Duration.zero),
];

/// A phone where a guest has already finished onboarding, with [workouts]
/// finished on the days before [testNow].
Future<MemoryStore> readyStore({int workouts = 0}) async {
  final store = MemoryStore();
  await LocalAuthRepository(store).continueAsGuest();
  final guest = UserStore(store, 'guest');
  await guest.write('profile', testProfile.toJson());
  for (var i = 0; i < workouts; i++) {
    final session = WorkoutSession(
      id: '$i',
      workoutId: 'run',
      workoutName: 'Run',
      startedAt: DateTime(2026, 12, 23 - i, 8),
      duration: Duration(minutes: 20 + i),
      calories: 200,
      distanceMeters: 3000,
    );
    await guest.write('sessions/$i', session.toJson());
    final log = DayLog(day: session.startedAt, weightKg: 60 + i / 2);
    await guest.write('days/${log.day.dayKey}', log.toJson());
  }
  return store;
}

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
    final button = find
        .descendant(
          of: find.bySubtype<ButtonStyleButton>(),
          matching: find.text(text),
        )
        .last;
    await ensureVisible(button);
    await pump();
    await tap(button);
    await settle();
  }

  /// Opens the sheet behind the + button and picks [action].
  Future<void> quickAdd(String action) async {
    final bar = find.byWidgetPredicate(
      (w) => w is NavigationBar || w is NavigationRail,
    );
    await tap(find.descendant(of: bar, matching: find.byIcon(Icons.add)));
    await settle();
    await tapText(action);
  }

  /// Opens a main place from the bottom bar or the side rail.
  Future<void> openTab(String label) async {
    final bar = find.byWidgetPredicate(
      (w) => w is NavigationBar || w is NavigationRail,
    );
    final tab = find.descendant(of: bar, matching: find.text(label));
    await ensureVisible(tab);
    await pump();
    await tap(tab);
    await settle();
  }

  /// Like pumpAndSettle, but works with the clock of a running workout.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }
}
