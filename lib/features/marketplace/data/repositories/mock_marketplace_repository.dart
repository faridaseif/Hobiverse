// Owner: M1.
import '../../../../core/constants/enums.dart';
import '../models/deal_person.dart';
import '../models/governorate_option.dart';
import '../models/hobby_option.dart';
import '../models/listing.dart';
import '../models/listing_image.dart';
import '../models/review.dart';
import '../models/offer.dart';
import 'marketplace_repository.dart';
import 'mock_marketplace_data.dart';

/// Keeps fake data in memory and follows the same rules as the database.
class MockMarketplaceRepository implements MarketplaceRepository {
  /// [currentUser] says who is signed in. Without it, that is Farida.
  MockMarketplaceRepository({String Function()? currentUser})
      : _currentUser = currentUser ?? (() => mockFarida);

  final String Function() _currentUser;
  final List<Listing> _listings = mockListings();
  final List<Offer> _offers = mockOffers();
  final List<Review> _reviews = mockReviews();
  // Saved listing ids of each user, oldest first.
  final Map<String, List<String>> _saved = {
    mockFarida: ['listing-1', 'listing-5'],
  };
  int _nextId = 100;

  @override
  String get currentUserId => _currentUser();

  @override
  Future<List<Listing>> getListings({
    List<String>? hobbyIds,
    double? maxPrice,
    ListingType? type,
    int? governorateId,
    String? searchText,
    String? sellerId,
    int limit = 20,
    int offset = 0,
  }) async {
    final search = (searchText ?? '').trim().toLowerCase();
    final result = _listings.where((l) {
      if (l.status != ListingStatus.active) return false;
      if (hobbyIds != null && hobbyIds.isNotEmpty) {
        if (!hobbyIds.contains(l.hobbyId)) return false;
      }
      if (maxPrice != null && (l.price == null || l.price! > maxPrice)) {
        return false;
      }
      if (type != null && l.type != type) return false;
      if (sellerId != null && l.sellerId != sellerId) return false;
      if (governorateId != null && l.governorateId != governorateId) {
        return false;
      }
      final hobby = mockHobbies().firstWhere((h) => h.id == l.hobbyId);
      final text =
          '${l.title} ${l.description} ${hobby.nameEn} ${hobby.nameAr}';
      return text.toLowerCase().contains(search);
    }).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result.skip(offset).take(limit).toList();
  }

  // The mock keeps local file paths, so there is nothing to convert.
  @override
  String getImageUrl(String path) => path;

  @override
  Future<List<HobbyOption>> getHobbies() async => mockHobbies();

  @override
  Future<List<GovernorateOption>> getGovernorates() async => mockGovernorates();

  @override
  Future<Listing?> getListingById(String id) async {
    final index = _listings.indexWhere((l) => l.id == id);
    return index == -1 ? null : _listings[index];
  }

  @override
  Future<List<Listing>> getMyActiveListings() async {
    final mine = await getMyListings();
    return mine.where((l) => l.status == ListingStatus.active).toList();
  }

  @override
  Future<List<Listing>> getMyListings() async {
    final result = _listings.where((l) => l.sellerId == currentUserId).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  @override
  Future<List<Listing>> getMyPurchases() async {
    final result = _listings.where((l) {
      return l.status != ListingStatus.active && l.buyerId == currentUserId;
    }).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  @override
  Future<Listing> createListing(Listing listing) async {
    _checkListing(listing);
    final saved = Listing.fromMap({
      ...listing.toMap(),
      'id': 'listing-${_nextId++}',
      'seller_id': currentUserId,
      'status': ListingStatus.active.name,
      'created_at': DateTime.now().toIso8601String(),
      'buyer_id': null,
    });
    _listings.add(saved);
    return saved;
  }

  @override
  Future<Listing> updateListing(Listing listing) async {
    final old = _myListing(listing.id);
    _checkListing(listing);
    // The seller, buyer, date and photos cannot be changed here.
    final saved = Listing.fromMap({
      ...listing.toMap(),
      'seller_id': old.sellerId,
      'created_at': old.createdAt.toIso8601String(),
      'buyer_id': old.buyerId,
    }).copyWith(images: old.images);
    _replaceListing(saved);
    return saved;
  }

  // Without chat yet, every other test user could be the buyer.
  @override
  Future<List<DealPerson>> getBuyerCandidates(String listingId) async {
    _myListing(listingId);
    return [
      for (final id in mockSellerNames.keys)
        if (id != currentUserId)
          DealPerson(id: id, name: mockSellerNames[id]!, avatarUrl: null),
    ];
  }

  @override
  Future<Listing> completeListing(String listingId, {String? buyerId}) async {
    final listing = _myListing(listingId);
    if (listing.status == ListingStatus.sold) {
      throw Exception('This deal is already completed');
    }
    if (buyerId == currentUserId) {
      throw Exception('You cannot be your own buyer');
    }
    return _sell(listing, buyerId);
  }

  @override
  Future<void> completeOffer(String offerId) async {
    final index = _offers.indexWhere((o) => o.id == offerId);
    if (index == -1) throw Exception('Offer not found');
    final offer = _offers[index];
    final wanted = _findListing(offer.listingId);
    final otherSwapper =
        offer.type == OfferType.swap && currentUserId == offer.offererId;
    if (offer.status != OfferStatus.accepted ||
        (currentUserId != wanted.sellerId && !otherSwapper)) {
      throw Exception('You are not allowed to do this');
    }
    if (wanted.status != ListingStatus.sold) _sell(wanted, offer.offererId);
    final offeredId = offer.offeredListingId;
    if (offeredId == null) return;
    final offered = _findListing(offeredId);
    if (offered.status != ListingStatus.sold) _sell(offered, wanted.sellerId);
  }

  @override
  Future<void> deleteListing(String id) async {
    _myListing(id);
    _listings.removeWhere((l) => l.id == id);
    for (final ids in _saved.values) {
      ids.remove(id);
    }
    _offers.removeWhere((o) => o.listingId == id || o.offeredListingId == id);
  }

  @override
  Future<ListingImage> uploadListingImage(
      String listingId, String filePath) async {
    final listing = _myListing(listingId);
    final image = ListingImage(
      id: 'image-${_nextId++}',
      listingId: listingId,
      path: filePath, // the mock keeps the local file path
      position: listing.images.isEmpty ? 0 : listing.images.last.position + 1,
      createdAt: DateTime.now(),
    );
    _replaceListing(listing.copyWith(images: [...listing.images, image]));
    return image;
  }

  @override
  Future<void> deleteListingImage(ListingImage image) async {
    final listing = _myListing(image.listingId);
    _replaceListing(listing.copyWith(images: [
      for (final other in listing.images)
        if (other.id != image.id) other,
    ]));
  }

  @override
  Future<List<Listing>> getSavedListings() async {
    final ids = _saved[currentUserId] ?? [];
    return [for (final id in ids.reversed) _findListing(id)];
  }

  @override
  Future<bool> toggleSaved(String listingId) async {
    final ids = _saved.putIfAbsent(currentUserId, () => []);
    if (ids.remove(listingId)) return false;
    _findListing(listingId);
    ids.add(listingId);
    return true;
  }

  @override
  Future<List<Offer>> getOffers() async {
    final result = _offers.where((o) {
      return o.offererId == currentUserId ||
          _findListing(o.listingId).sellerId == currentUserId;
    }).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  @override
  Future<Offer> sendOffer({
    required String listingId,
    required OfferType type,
    String? offeredListingId,
    String? message,
  }) async {
    final listing = _findListing(listingId);
    const listingTypes = {
      OfferType.buy: ListingType.sell,
      OfferType.swap: ListingType.swap,
      OfferType.free: ListingType.giveaway,
    };
    if (listing.type != listingTypes[type] ||
        listing.status != ListingStatus.active ||
        listing.sellerId == currentUserId) {
      throw Exception('You cannot make an offer on this listing');
    }
    if (type == OfferType.swap &&
        offeredListingId == null &&
        (message ?? '').trim().isEmpty) {
      throw Exception('Offer one of your listings or write a message');
    }
    if (offeredListingId != null &&
        (type != OfferType.swap ||
            offeredListingId == listingId ||
            _myListing(offeredListingId).status != ListingStatus.active)) {
      throw Exception('The listing you offered is not available');
    }
    final alreadySent = _offers.any((o) =>
        o.listingId == listingId &&
        o.offererId == currentUserId &&
        o.status == OfferStatus.pending);
    if (alreadySent) {
      throw Exception('You already have a pending offer on this listing');
    }

    final offer = Offer(
      id: 'offer-${_nextId++}',
      listingId: listingId,
      type: type,
      offererId: currentUserId,
      offeredListingId: offeredListingId,
      message: message,
      status: OfferStatus.pending,
      createdAt: DateTime.now(),
    );
    _offers.add(offer);
    return offer;
  }

  @override
  Future<Offer> respondToOffer(String offerId, OfferStatus status) async {
    final index = _offers.indexWhere((o) => o.id == offerId);
    if (index == -1) throw Exception('Offer not found');
    final offer = _offers[index];
    if (offer.status != OfferStatus.pending || status == OfferStatus.pending) {
      throw Exception('This offer cannot be changed');
    }
    final allowedUser = status == OfferStatus.cancelled
        ? offer.offererId
        : _findListing(offer.listingId).sellerId;
    if (allowedUser != currentUserId) {
      throw Exception('You are not allowed to do this');
    }
    if (status == OfferStatus.accepted) _accept(offer);

    _offers[index] = offer.copyWith(status: status);
    return _offers[index];
  }

  // Reserves the listings, records who gets them and declines other offers.
  void _accept(Offer offer) {
    final wanted = _findListing(offer.listingId);
    final offeredId = offer.offeredListingId;
    final offered = offeredId == null ? null : _findListing(offeredId);
    // Check both before changing either one.
    if (wanted.status != ListingStatus.active ||
        (offered != null && offered.status != ListingStatus.active)) {
      throw Exception('A listing in this offer is no longer available');
    }
    _replaceListing(wanted.copyWith(
      status: ListingStatus.reserved,
      buyerId: offer.offererId,
    ));
    if (offered != null) {
      _replaceListing(offered.copyWith(
        status: ListingStatus.reserved,
        buyerId: wanted.sellerId,
      ));
    }
    for (var i = 0; i < _offers.length; i++) {
      final other = _offers[i];
      if (other.id != offer.id &&
          other.status == OfferStatus.pending &&
          (other.listingId == wanted.id || other.listingId == offeredId)) {
        _offers[i] = other.copyWith(status: OfferStatus.declined);
      }
    }
  }

  @override
  Future<List<Review>> getReviewsForUser(String userId) async {
    final result = _reviews.where((r) => r.revieweeId == userId).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  @override
  Future<List<Review>> getMyReviews() async {
    return _reviews.where((r) => r.reviewerId == currentUserId).toList();
  }

  @override
  Future<Review> addReview({
    required String revieweeId,
    required String listingId,
    required int rating,
    String? comment,
  }) async {
    if (rating < 1 || rating > 5) throw Exception('Rating must be 1 to 5');
    if (revieweeId == currentUserId) {
      throw Exception('You cannot review yourself');
    }
    final listing = _findListing(listingId);
    final people = [currentUserId, revieweeId];
    // Only the seller and the buyer, after the deal is completed.
    if (listing.status != ListingStatus.sold ||
        !people.contains(listing.sellerId) ||
        !people.contains(listing.buyerId)) {
      throw Exception('You can only review after a deal');
    }
    final alreadyReviewed = _reviews.any((r) =>
        r.reviewerId == currentUserId &&
        r.revieweeId == revieweeId &&
        r.listingId == listingId);
    if (alreadyReviewed) throw Exception('You already reviewed this deal');

    final review = Review(
      id: 'review-${_nextId++}',
      reviewerId: currentUserId,
      revieweeId: revieweeId,
      listingId: listingId,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );
    _reviews.add(review);
    return review;
  }

  // Finds a listing or throws.
  Listing _findListing(String id) {
    return _listings.firstWhere((l) => l.id == id,
        orElse: () => throw Exception('Listing not found'));
  }

  // Finds a listing and makes sure it belongs to me.
  Listing _myListing(String id) {
    final listing = _findListing(id);
    if (listing.sellerId != currentUserId) {
      throw Exception('This is not your listing');
    }
    return listing;
  }

  // Saves the listing as sold to [buyerId].
  Listing _sell(Listing listing, String? buyerId) {
    final sold = Listing.fromMap({
      ...listing.toMap(),
      'status': ListingStatus.sold.name,
      'buyer_id': buyerId,
    }).copyWith(images: listing.images);
    _replaceListing(sold);
    return sold;
  }

  void _replaceListing(Listing listing) {
    final index = _listings.indexWhere((l) => l.id == listing.id);
    _listings[index] = listing;
  }

  // A sale needs a price above 0. The model already handles the other types.
  void _checkListing(Listing listing) {
    if (listing.title.trim().isEmpty) throw Exception('A title is required');
    if (listing.type == ListingType.sell && (listing.price ?? 0) <= 0) {
      throw Exception('A listing for sale needs a price above 0');
    }
  }
}
