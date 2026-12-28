// Owner: M4.
import 'package:geolocator/geolocator.dart';

import '../models/geo_point.dart';
import 'governorate_centers.dart';
import 'location_service.dart';

/// Reads the phone's position with geolocator, once per request.
/// Low accuracy is enough, works faster indoors and is more private.
class GpsLocationService implements LocationService {
  // How long to wait for a position before giving up.
  static const _patience = Duration(seconds: 20);

  @override
  Future<GeoPoint> getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationOffException();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw LocationDeniedException();
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: _patience,
      ),
    );
    return GeoPoint(lat: position.latitude, lng: position.longitude);
  }

  @override
  Future<int> detectGovernorateId() async {
    final point = await getPosition();
    return nearestGovernorateId(point.lat, point.lng);
  }
}
