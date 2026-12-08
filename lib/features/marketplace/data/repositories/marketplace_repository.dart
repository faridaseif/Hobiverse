// Owner: M1.
import '../../../../core/constants/enums.dart';
import '../models/deal_person.dart';
import '../models/governorate_option.dart';
import '../models/hobby_option.dart';
import '../models/listing.dart';
import '../models/listing_image.dart';
import '../models/review.dart';
import '../models/swap_offer.dart';
import 'listings_repository.dart';

/// Everything the marketplace can do. getListings comes from ListingsRepository.
/// Methods that break a marketplace rule throw an Exception.
abstract class MarketplaceRepository implements ListingsRepository {
  /// The id of the signed-in user.
  String get currentUserId;

  /// The hobbies a listing can belong to, by name.
  Future<List<HobbyOption>> getHobbies();

  /// The governorates, in their official order.
  Future<List<GovernorateOption>> getGovernorates();

  /// One listing, or null if it no longer exists.
  Future<Listing?> getListingById(String id);

  /// Your own listings that are still active, newest first.
  Future<List<Listing>> getMyActiveListings();

  /// All your listings (active, reserved and sold), newest first.
  Future<List<Listing>> getMyListings();

  /// Completed listings that went to you (bought, free or swapped), newest first.
  Future<List<Listing>> getMyPurchases();

  /// Saves a new listing. The id, seller, status and date are filled in for you.
  Future<Listing> createListing(Listing listing);

  /// Saves changes to your own listing. It never changes who got it.
  Future<Listing> updateListing(Listing listing);

  /// The people your listing could have gone to.
  Future<List<DealPerson>> getBuyerCandidates(String listingId);

  /// Marks your listing as sold and records who got it.
  /// A null [buyerId] means someone outside Hobiverse.
  Future<Listing> completeListing(String listingId, {String? buyerId});

  /// Marks both listings of an accepted swap as done. Either person can do it.
  Future<void> completeSwap(String offerId);

  /// Deletes your own listing.
  Future<void> deleteListing(String id);

  /// Adds a photo from the phone to your own listing.
  Future<ListingImage> uploadListingImage(String listingId, String filePath);

  /// Removes a photo from your own listing.
  Future<void> deleteListingImage(ListingImage image);

  /// The listings you saved, most recently saved first.
  Future<List<Listing>> getSavedListings();

  /// Saves or unsaves a listing. Returns true if it is now saved.
  Future<bool> toggleSaved(String listingId);

  /// Offers you sent and offers on your listings, newest first.
  Future<List<SwapOffer>> getSwapOffers();

  /// Offers a swap. Give one of your listings, a message, or both.
  Future<SwapOffer> sendSwapOffer({
    required String listingId,
    String? offeredListingId,
    String? message,
  });

  /// The seller accepts or declines a pending offer; the offerer cancels it.
  /// Accepting reserves both listings.
  Future<SwapOffer> respondToSwapOffer(String offerId, SwapOfferStatus status);

  /// Reviews written about a user, newest first.
  Future<List<Review>> getReviewsForUser(String userId);

  /// Reviews you have written.
  Future<List<Review>> getMyReviews();

  /// Reviews the other person after a deal on a listing.
  Future<Review> addReview({
    required String revieweeId,
    required String listingId,
    required int rating,
    String? comment,
  });
}
