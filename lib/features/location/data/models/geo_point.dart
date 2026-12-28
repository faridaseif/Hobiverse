// Owner: M4.
import 'dart:math';

/// A position on the map.
class GeoPoint {
  /// Creates a position.
  const GeoPoint({required this.lat, required this.lng});

  final double lat;
  final double lng;

  /// The distance to [other] in kilometres, in a straight line.
  double distanceTo(GeoPoint other) {
    const earthRadius = 6371.0;
    double radians(double degrees) => degrees * pi / 180;
    final dLat = radians(other.lat - lat) / 2;
    final dLng = radians(other.lng - lng) / 2;
    final a = sin(dLat) * sin(dLat) +
        cos(radians(lat)) * cos(radians(other.lat)) * sin(dLng) * sin(dLng);
    return 2 * earthRadius * asin(min(1, sqrt(a)));
  }

  /// Builds a position from a map with `lat` and `lng`.
  factory GeoPoint.fromMap(Map<String, dynamic> map) {
    return GeoPoint(
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
    );
  }

  /// Turns the position into a map.
  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng};
}
