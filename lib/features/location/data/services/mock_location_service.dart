// Owner: M4.
import 'location_service.dart';

/// Pretends the phone is in Cairo, so mock mode needs no GPS.
class MockLocationService implements LocationService {
  @override
  Future<int> detectGovernorateId() async => 1;
}
