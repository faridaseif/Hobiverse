// Owner: M4.

/// CONTRACT for the phone's location. Owner: M4.
abstract class LocationService {
  /// Finds which governorate the phone is in. Throws [LocationOffException]
  /// or [LocationDeniedException] when the location can't be read.
  Future<int> detectGovernorateId();
}

/// The phone's location setting is turned off.
class LocationOffException implements Exception {}

/// The user didn't allow the app to read the location.
class LocationDeniedException implements Exception {}
