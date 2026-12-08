// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/listing.dart';
import 'current_user_provider.dart';
import 'marketplace_repository_provider.dart';

/// All your listings, whatever their status.
final myListingsProvider =
    AsyncNotifierProvider.autoDispose<MyListingsNotifier, List<Listing>>(
  MyListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads your listings.
class MyListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads the listings.
  @override
  Future<List<Listing>> build() {
    ref.watch(currentUserIdProvider); // reload for another user
    return ref.watch(marketplaceRepositoryProvider).getMyListings();
  }
}
