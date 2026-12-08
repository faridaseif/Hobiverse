// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_provider.dart';
import '../../data/repositories/listings_repository.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/mock_marketplace_repository.dart';
import '../../data/repositories/supabase_marketplace_repository.dart';
import 'mock_user_provider.dart';

/// True uses the fake data (no sign-in needed). Set to false for Supabase.
const useMockMarketplace = true;

/// The marketplace repository.
final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  if (useMockMarketplace) {
    // DEV ONLY: remove when login is ready
    // read, not watch: switching users must keep the same fake data.
    return MockMarketplaceRepository(
      currentUser: () => ref.read(mockUserProvider),
    );
  }
  return SupabaseMarketplaceRepository(ref.watch(supabaseProvider));
});

/// The read-only contract for other features (same object as above).
final listingsRepositoryProvider = Provider<ListingsRepository>(
    (ref) => ref.watch(marketplaceRepositoryProvider));
