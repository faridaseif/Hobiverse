// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../data/models/governorate.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/mock_location_repository.dart';
import '../../data/repositories/supabase_location_repository.dart';
import '../../data/services/address_service.dart';
import '../../data/services/gps_location_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/mock_location_service.dart';
import '../../data/services/nominatim_address_service.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

/// The location repository: mock in mock mode, else Supabase.
final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  if (useMockData) return MockLocationRepository();
  return SupabaseLocationRepository(ref.watch(supabaseProvider));
});

/// All governorates, loaded once.
final governoratesProvider =
    AsyncNotifierProvider<GovernoratesNotifier, List<Governorate>>(
  GovernoratesNotifier.new,
);

/// Loads the governorates list.
class GovernoratesNotifier extends AsyncNotifier<List<Governorate>> {
  /// Loads the list from the repository.
  @override
  Future<List<Governorate>> build() {
    return ref.watch(locationRepositoryProvider).getGovernorates();
  }
}

/// Reads the phone's location: pretends Cairo in mock mode, else GPS.
final locationServiceProvider = Provider<LocationService>((ref) {
  if (useMockData) return MockLocationService();
  return GpsLocationService();
});

/// Finds the address of a pin: a fixed one in mock mode, else OpenStreetMap.
final addressServiceProvider = Provider<AddressService>((ref) {
  if (useMockData) return MockAddressService();
  return NominatimAddressService();
});

/// The signed-in user's governorate id from their profile, or null if they
/// haven't set one. Other features watch this (for example "Nearby").
final myGovernorateProvider = Provider<int?>((ref) {
  return ref.watch(myProfileProvider).value?.governorateId;
});
