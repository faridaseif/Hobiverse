// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/listing.dart';
import '../../data/models/review.dart';
import 'current_user_provider.dart';
import 'marketplace_repository_provider.dart';

/// The latest copy of one listing (null if it was deleted).
final listingDetailsProvider = AsyncNotifierProvider.autoDispose
    .family<ListingDetailsNotifier, Listing?, String>(
  ListingDetailsNotifier.new,
  retry: (count, error) => null,
);

/// Loads one listing.
class ListingDetailsNotifier extends AsyncNotifier<Listing?> {
  /// Remembers which listing to load.
  ListingDetailsNotifier(this.listingId);

  final String listingId;

  /// Loads the listing.
  @override
  Future<Listing?> build() {
    return ref.watch(marketplaceRepositoryProvider).getListingById(listingId);
  }
}

/// Other people's active listings of one hobby, for "More like this".
final similarListingsProvider = AsyncNotifierProvider.autoDispose
    .family<SimilarListingsNotifier, List<Listing>, String>(
  SimilarListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the listings of a hobby.
class SimilarListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Remembers which hobby to load.
  SimilarListingsNotifier(this.hobbyId);

  final String hobbyId;

  /// Loads the listings.
  @override
  Future<List<Listing>> build() async {
    final me = ref.watch(currentUserIdProvider);
    final all = await ref
        .watch(marketplaceRepositoryProvider)
        .getListings(hobbyIds: [hobbyId], limit: 10);
    return [
      for (final item in all)
        if (item.sellerId != me) item,
    ];
  }
}

/// The reviews written about a seller.
final sellerReviewsProvider = AsyncNotifierProvider.autoDispose
    .family<SellerReviewsNotifier, List<Review>, String>(
  SellerReviewsNotifier.new,
  retry: (count, error) => null,
);

/// Loads a seller's reviews.
class SellerReviewsNotifier extends AsyncNotifier<List<Review>> {
  /// Remembers whose reviews to load.
  SellerReviewsNotifier(this.sellerId);

  final String sellerId;

  /// Loads the reviews.
  @override
  Future<List<Review>> build() {
    return ref.watch(marketplaceRepositoryProvider).getReviewsForUser(sellerId);
  }
}

/// My active listings, to pick from when offering a swap.
final myActiveListingsProvider =
    AsyncNotifierProvider.autoDispose<MyActiveListingsNotifier, List<Listing>>(
  MyActiveListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads my active listings.
class MyActiveListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads the listings.
  @override
  Future<List<Listing>> build() {
    ref.watch(currentUserIdProvider); // reload for another user
    return ref.watch(marketplaceRepositoryProvider).getMyActiveListings();
  }
}
