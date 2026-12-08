// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/mock_marketplace_data.dart';
import '../../data/repositories/mock_marketplace_repository.dart';
import 'marketplace_repository_provider.dart';

/// Seller names by user id. Only the mock data has them for now.
// TODO(M1): use M4's ProfileRepository.getProfile(id) when it exists.
final sellerNamesProvider = Provider<Map<String, String>>((ref) {
  final repository = ref.watch(marketplaceRepositoryProvider);
  return repository is MockMarketplaceRepository ? mockSellerNames : {};
});
