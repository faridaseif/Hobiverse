// Owner: M4.
import 'package:geolocator/geolocator.dart';

import 'governorate_centers.dart';
import 'location_service.dart';

/// Reads the phone's position with geolocator and picks the nearest
/// governorate. Low accuracy is enough and works faster indoors.
class GpsLocationService implements LocationService {
  @override
  Future<int> detectGovernorateId() async {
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
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
    return nearestGovernorateId(position.latitude, position.longitude);
  }
}
