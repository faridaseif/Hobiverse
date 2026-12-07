// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../data/models/swap_offer.dart';
import 'listings_provider.dart';
import 'marketplace_repository_provider.dart';
import 'saved_listings_provider.dart';

/// Offers the user sent and received.
final swapOffersProvider =
    AsyncNotifierProvider<SwapOffersNotifier, List<SwapOffer>>(
        SwapOffersNotifier.new);

/// Loads swap offers, sends new ones and answers them.
class SwapOffersNotifier extends AsyncNotifier<List<SwapOffer>> {
  /// Loads the offers.
  @override
  Future<List<SwapOffer>> build() {
    return ref.watch(marketplaceRepositoryProvider).getSwapOffers();
  }

  /// Sends an offer on someone's swap listing.
  Future<void> sendOffer({
    required String listingId,
    String? offeredListingId,
    String? message,
  }) async {
    await ref.read(marketplaceRepositoryProvider).sendSwapOffer(
          listingId: listingId,
          offeredListingId: offeredListingId,
          message: message,
        );
    ref.invalidateSelf();
  }

  /// Accepts, declines or cancels an offer.
  Future<void> respond(String offerId, SwapOfferStatus status) async {
    await ref
        .read(marketplaceRepositoryProvider)
        .respondToSwapOffer(offerId, status);
    ref.invalidateSelf();
    // Accepting reserves listings, so the other lists changed too.
    ref.invalidate(listingsProvider);
    ref.invalidate(savedListingsProvider);
  }
}
