// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../data/models/deal_person.dart';
import 'current_user_provider.dart';
import 'listing_details_provider.dart';
import 'marketplace_repository_provider.dart';

/// A completed deal you have not reviewed yet.
class PendingReview {
  /// Creates it.
  PendingReview({required this.listingId, required this.partnerId});

  final String listingId; // the review is saved on this listing
  final String partnerId; // the person to review
}

/// The review you still owe for a listing, or null if there is none.
final pendingReviewProvider = AsyncNotifierProvider.autoDispose
    .family<PendingReviewNotifier, PendingReview?, String>(
  PendingReviewNotifier.new,
  retry: (count, error) => null,
);

/// Finds the other person of a deal and saves your review of them.
class PendingReviewNotifier extends AsyncNotifier<PendingReview?> {
  /// Remembers which listing to check.
  PendingReviewNotifier(this.listingId);

  final String listingId;

  /// Looks for the deal, then checks you have not reviewed it.
  @override
  Future<PendingReview?> build() async {
    final me = ref.watch(currentUserIdProvider);
    final repository = ref.watch(marketplaceRepositoryProvider);
    final listing = await repository.getListingById(listingId);
    if (listing == null || listing.status != ListingStatus.sold) return null;

    PendingReview? deal;
    // A swap is reviewed once, on the listing the offer was made on.
    for (final offer in await repository.getOffers()) {
      if (offer.type != OfferType.swap) continue;
      if (offer.status != OfferStatus.accepted) continue;
      if (offer.listingId != listingId && offer.offeredListingId != listingId) {
        continue;
      }
      final wanted = await repository.getListingById(offer.listingId);
      if (wanted == null || wanted.status != ListingStatus.sold) return null;
      deal = PendingReview(
        listingId: wanted.id,
        partnerId: offer.offererId == me ? wanted.sellerId : offer.offererId,
      );
    }
    // Otherwise it is between the seller and the recorded buyer.
    final buyer = listing.buyerId;
    if (deal == null && buyer != null) {
      if (me == listing.sellerId) {
        deal = PendingReview(listingId: listingId, partnerId: buyer);
      } else if (me == buyer) {
        deal = PendingReview(listingId: listingId, partnerId: listing.sellerId);
      }
    }
    if (deal == null) return null;

    for (final review in await repository.getMyReviews()) {
      if (review.listingId == deal.listingId &&
          review.revieweeId == deal.partnerId) {
        return null;
      }
    }
    return deal;
  }

  /// Saves the review, then hides the "Rate" buttons and updates the rating.
  Future<void> submit(PendingReview deal, int rating, String comment) async {
    await ref.read(marketplaceRepositoryProvider).addReview(
          revieweeId: deal.partnerId,
          listingId: deal.listingId,
          rating: rating,
          comment: comment.isEmpty ? null : comment,
        );
    ref.invalidate(sellerReviewsProvider(deal.partnerId));
    ref.invalidate(pendingReviewProvider);
  }
}

/// The people your listing could have gone to.
final buyerCandidatesProvider = AsyncNotifierProvider.autoDispose
    .family<BuyerCandidatesNotifier, List<DealPerson>, String>(
  BuyerCandidatesNotifier.new,
  retry: (count, error) => null,
);

/// Loads the people for "Who got it?".
class BuyerCandidatesNotifier extends AsyncNotifier<List<DealPerson>> {
  /// Remembers which listing was completed.
  BuyerCandidatesNotifier(this.listingId);

  final String listingId;

  /// Loads the people.
  @override
  Future<List<DealPerson>> build() {
    return ref
        .watch(marketplaceRepositoryProvider)
        .getBuyerCandidates(listingId);
  }
}
