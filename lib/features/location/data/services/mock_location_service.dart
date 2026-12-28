// Owner: M4.
import '../models/geo_point.dart';
import 'location_service.dart';

/// Pretends the phone is in the center of Cairo, so tests need no GPS.
class MockLocationService implements LocationService {
  @override
  Future<GeoPoint> getPosition() async =>
      const GeoPoint(lat: 30.04, lng: 31.24);

  @override
  Future<int> detectGovernorateId() async => 1;
}
