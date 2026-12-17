import '../models/governorate.dart';

/// CONTRACT for location. Owner: M4.
/// Other members use ONLY this interface, never the tables directly.
abstract class LocationRepository {
  /// All governorates, in their official order (Cairo first).
  Future<List<Governorate>> getGovernorates();
}
