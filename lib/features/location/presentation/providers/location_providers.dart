// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../data/models/governorate.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/mock_location_repository.dart';
import '../../data/repositories/supabase_location_repository.dart';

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
