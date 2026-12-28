// Owner: M4.
import '../models/geo_point.dart';

/// CONTRACT for turning a place on the map into an address. Owner: M4.
abstract class AddressService {
  /// The address of [point] in this language ('ar' or 'en'), or null when
  /// there is none. Throws when the service can't be reached.
  Future<String?> addressOf(GeoPoint point, String languageCode);
}

/// Always finds the same address, so tests need no internet.
class MockAddressService implements AddressService {
  @override
  Future<String?> addressOf(GeoPoint point, String languageCode) async =>
      languageCode == 'ar'
          ? 'شارع ٢٦ يوليو، الزمالك'
          : '26th of July St, Zamalek';
}
