// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_provider.dart';
import '../../data/repositories/listings_repository.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/mock_marketplace_repository.dart';
import '../../data/repositories/supabase_marketplace_repository.dart';

/// Change to true to go back to the fake data (no sign-in needed).
const useMockMarketplace = false;

/// The marketplace repository.
final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  if (useMockMarketplace) return MockMarketplaceRepository();
  return SupabaseMarketplaceRepository(ref.watch(supabaseProvider));
});

/// The read-only contract for other features (same object as above).
final listingsRepositoryProvider = Provider<ListingsRepository>(
    (ref) => ref.watch(marketplaceRepositoryProvider));
