import 'dart:math';

/// A place on the map, in degrees.
typedef GeoPoint = ({double lat, double lng});

/// Metres between two points along the surface of the earth (haversine).
double metersBetween(GeoPoint a, GeoPoint b) {
  const earthRadius = 6371000;
  double radians(double degrees) => degrees * pi / 180;

  final dLat = radians(b.lat - a.lat);
  final dLng = radians(b.lng - a.lng);
  final h =
      pow(sin(dLat / 2), 2) +
      cos(radians(a.lat)) * cos(radians(b.lat)) * pow(sin(dLng / 2), 2);
  return 2 * earthRadius * asin(sqrt(h));
}
