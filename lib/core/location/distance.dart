import 'dart:math' as math;

/// A point on the map.
typedef GeoPoint = ({double lat, double lng});

/// Distance helpers (no platform code, easy to test).
class Distance {
  Distance._();

  /// Great-circle distance in metres (haversine).
  static double meters(GeoPoint a, GeoPoint b) {
    const earthRadius = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.lat - a.lat);
    final dLng = rad(b.lng - a.lng);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.lat)) *
            math.cos(rad(b.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadius * math.asin(math.min(1, math.sqrt(h)));
  }

  /// "900 m", "1 km 900 m", "2 km", "35 km" — metres are rounded to 10 m
  /// below 10 km and dropped from 100 km on.
  static String format(double meters) {
    if (meters < 0) meters = 0;
    if (meters < 1000) {
      final m = (meters / 10).round() * 10;
      return m >= 1000 ? '1 km' : '${m == 0 ? 10 : m} m';
    }
    if (meters >= 100000) return '${(meters / 1000).round()} km';
    final rounded = meters < 10000
        ? (meters / 10).round() * 10
        : (meters / 100).round() * 100;
    final km = rounded ~/ 1000;
    final m = rounded % 1000;
    return m == 0 ? '$km km' : '$km km $m m';
  }
}
