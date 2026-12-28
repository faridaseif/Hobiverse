// Owner: M4.
import '../models/geo_point.dart';

/// CONTRACT for the phone's location. Owner: M4.
/// The location is read once, when the user asks for it, and never followed.
abstract class LocationService {
  /// Where the phone is, roughly. Throws [LocationOffException] or
  /// [LocationDeniedException] when the location can't be read.
  Future<GeoPoint> getPosition();

  /// Finds which governorate the phone is in. Throws like [getPosition].
  Future<int> detectGovernorateId();
}

/// The phone's location setting is turned off.
class LocationOffException implements Exception {}

/// The user didn't allow the app to read the location.
class LocationDeniedException implements Exception {}
