// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/listings_repository.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/mock_marketplace_repository.dart';
import '../../data/repositories/supabase_marketplace_repository.dart';

/// True uses the fake data (no sign-in needed). Follows the app-wide switch
/// in lib/core/config/app_mode.dart.
bool get useMockMarketplace => useMockData;

/// The marketplace repository.
final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  if (useMockMarketplace) {
    // read, not watch: switching users must keep the same fake data.
    return MockMarketplaceRepository(
      currentUser: () => ref.read(authProvider) ?? '',
    );
  }
  return SupabaseMarketplaceRepository(ref.watch(supabaseProvider));
});

/// The read-only contract for other features (same object as above).
final listingsRepositoryProvider = Provider<ListingsRepository>(
    (ref) => ref.watch(marketplaceRepositoryProvider));
