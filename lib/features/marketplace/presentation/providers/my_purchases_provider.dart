// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/listing.dart';
import 'current_user_provider.dart';
import 'marketplace_repository_provider.dart';

/// The listings you got or are getting: bought, free or swapped for.
final myPurchasesProvider =
    AsyncNotifierProvider.autoDispose<MyPurchasesNotifier, List<Listing>>(
  MyPurchasesNotifier.new,
  retry: (count, error) => null,
);

/// Loads your purchases.
class MyPurchasesNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads the listings.
  @override
  Future<List<Listing>> build() {
    ref.watch(currentUserIdProvider); // reload for another user
    return ref.watch(marketplaceRepositoryProvider).getMyPurchases();
  }
}
