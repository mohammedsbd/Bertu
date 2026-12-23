import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:stride_domain/stride_domain.dart';

abstract interface class LocationTracker {
  /// Asks for permission if needed. False when location cannot be used.
  Future<bool> prepare();

  Stream<GeoPoint> points();
}

class GpsLocationTracker implements LocationTracker {
  const GpsLocationTracker();

  /// Readings less exact than this make the route jump around.
  static const _worstAccuracyMeters = 30;

  @override
  Future<bool> prepare() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Stream<GeoPoint> points() =>
      Geolocator.getPositionStream(locationSettings: _settings)
          .where((position) => position.accuracy <= _worstAccuracyMeters)
          .map((position) => (lat: position.latitude, lng: position.longitude));

  LocationSettings get _settings {
    const accuracy = LocationAccuracy.best;
    const distanceFilter = 5;
    if (kIsWeb) {
      return const LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      );
    }
    return switch (defaultTargetPlatform) {
      // The notification lets Android keep measuring with the screen off.
      TargetPlatform.android => AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        // Use the phone's GPS directly. Google's location client fails when
        // the user has "Location Accuracy" turned off.
        forceLocationManager: true,
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Workout in progress',
          notificationText: 'Stride is measuring your route.',
          notificationChannelName: 'Outdoor workouts',
          notificationIcon: AndroidResource(
            name: 'ic_notification',
            defType: 'drawable',
          ),
          setOngoing: true,
        ),
      ),
      TargetPlatform.iOS => AppleSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        activityType: ActivityType.fitness,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
      ),
      _ => const LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      ),
    };
  }
}

final locationTrackerProvider = Provider<LocationTracker>(
  (ref) => const GpsLocationTracker(),
);
