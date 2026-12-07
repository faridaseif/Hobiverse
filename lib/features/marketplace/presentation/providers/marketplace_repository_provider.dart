// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/listings_repository.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/mock_marketplace_repository.dart';

/// The marketplace repository. Swap the mock for Supabase here later.
final marketplaceRepositoryProvider =
    Provider<MarketplaceRepository>((ref) => MockMarketplaceRepository());

/// The read-only contract for other features (same object as above).
final listingsRepositoryProvider = Provider<ListingsRepository>(
    (ref) => ref.watch(marketplaceRepositoryProvider));
