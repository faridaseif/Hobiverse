// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../../notifications/data/models/app_notification.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../data/models/offer.dart';
import 'current_user_provider.dart';
import 'deal_providers.dart';
import 'listing_details_provider.dart';
import 'listings_provider.dart';
import 'marketplace_repository_provider.dart';
import 'my_listings_provider.dart';
import 'my_purchases_provider.dart';
import 'saved_listings_provider.dart';

/// Offers the user sent and received.
final offersProvider =
    AsyncNotifierProvider<OffersNotifier, List<Offer>>(OffersNotifier.new,
        // No automatic retries: the screen shows an error with a retry button.
        retry: (count, error) => null);

/// Loads offers, sends new ones and answers them.
class OffersNotifier extends AsyncNotifier<List<Offer>> {
  /// Loads the offers.
  @override
  Future<List<Offer>> build() {
    ref.watch(currentUserIdProvider); // reload for another user
    // Someone sent or answered an offer, or reviewed you: show it now.
    ref.listen(notificationsProvider, (before, now) {
      final old = before?.value;
      if (old != null && _dealCount(now.value) > _dealCount(old)) {
        _reloadAll();
      }
    });
    return ref.watch(marketplaceRepositoryProvider).getOffers();
  }

  // How many notifications are about offers and finished deals.
  int _dealCount(List<AppNotification>? list) {
    var count = 0;
    for (final n in list ?? <AppNotification>[]) {
      if (n.type == NotificationType.swapOffer) count++;
      if (n.type == NotificationType.review) count++;
    }
    return count;
  }

  // Loads the offers again, and the item screens, because an answer also
  // reserves or sells listings.
  void _reloadAll() {
    ref.invalidateSelf();
    ref.invalidate(listingsProvider);
    ref.invalidate(savedListingsProvider);
    ref.invalidate(listingDetailsProvider);
    ref.invalidate(myListingsProvider);
    ref.invalidate(myActiveListingsProvider);
    ref.invalidate(myPurchasesProvider);
    ref.invalidate(pendingReviewProvider);
    ref.invalidate(sellerReviewsProvider);
  }

  /// Sends a request on someone's listing.
  Future<void> sendOffer({
    required String listingId,
    required OfferType type,
    String? offeredListingId,
    String? message,
  }) async {
    await ref.read(marketplaceRepositoryProvider).sendOffer(
          listingId: listingId,
          type: type,
          offeredListingId: offeredListingId,
          message: message,
        );
    ref.invalidateSelf();
  }

  /// Accepts, declines or cancels an offer.
  Future<void> respond(String offerId, OfferStatus status) async {
    try {
      await ref
          .read(marketplaceRepositoryProvider)
          .respondToOffer(offerId, status);
    } finally {
      // Reload even after an error: the offer may have changed elsewhere.
      _reloadAll();
    }
  }
}
