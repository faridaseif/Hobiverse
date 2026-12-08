// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../data/models/form_photo.dart';
import '../../data/models/listing.dart';
import '../../data/models/listing_image.dart';
import 'current_user_provider.dart';
import 'deal_providers.dart';
import 'listing_details_provider.dart';
import 'marketplace_repository_provider.dart';
import 'my_listings_provider.dart';
import 'my_purchases_provider.dart';
import 'saved_listings_provider.dart';
import 'swap_offers_provider.dart';

/// The browse list, with its filters.
final listingsProvider =
    AsyncNotifierProvider<ListingsNotifier, List<Listing>>(ListingsNotifier.new,
        // No automatic retries: the screen shows an error with a retry button.
        retry: (count, error) => null);

/// Loads listings and creates, edits or deletes them.
/// Errors from these methods are thrown, so screens can show a SnackBar.
class ListingsNotifier extends AsyncNotifier<List<Listing>> {
  String? hobbyId;
  double? maxPrice;
  ListingType? type;
  int? governorateId;
  String searchText = '';

  /// Loads the listings that match the current filters, except your own.
  @override
  Future<List<Listing>> build() async {
    final me = ref.watch(currentUserIdProvider);
    final selectedHobby = hobbyId;
    final all = await ref.watch(marketplaceRepositoryProvider).getListings(
          hobbyIds: selectedHobby == null ? null : [selectedHobby],
          maxPrice: maxPrice,
          type: type,
          governorateId: governorateId,
          searchText: searchText,
        );
    return [
      for (final item in all)
        if (item.sellerId != me) item,
    ];
  }

  /// Replaces all filters. Anything left out is cleared.
  Future<void> setFilters({
    String? hobbyId,
    double? maxPrice,
    ListingType? type,
    int? governorateId,
    String searchText = '',
  }) async {
    this.hobbyId = hobbyId;
    this.maxPrice = maxPrice;
    this.type = type;
    this.governorateId = governorateId;
    this.searchText = searchText;
    await reload();
  }

  /// Shows one hobby (null for all) and keeps the other filters.
  Future<void> setHobby(String? id) => _keepAndSet(id, type, searchText);

  /// Shows one listing type (null for all) and keeps the other filters.
  Future<void> setType(ListingType? value) =>
      _keepAndSet(hobbyId, value, searchText);

  /// Searches for [text] and keeps the other filters.
  Future<void> setSearch(String text) => _keepAndSet(hobbyId, type, text);

  Future<void> _keepAndSet(String? hobby, ListingType? kind, String text) {
    return setFilters(
      hobbyId: hobby,
      type: kind,
      searchText: text,
      maxPrice: maxPrice,
      governorateId: governorateId,
    );
  }

  /// Loads the list again (for pull to refresh).
  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }

  /// Creates the listing (when its id is empty) or updates it, then uploads the
  /// new photos and deletes the removed ones. [photos] and [removed] are updated
  /// as each step works, so trying again after an error repeats nothing.
  Future<Listing> saveListing(
    Listing listing, {
    required List<FormPhoto> photos,
    required List<ListingImage> removed,
    required void Function(Listing stored) onStored,
  }) async {
    final repository = ref.read(marketplaceRepositoryProvider);
    try {
      final stored = listing.id.isEmpty
          ? await repository.createListing(listing)
          : await repository.updateListing(listing);
      onStored(stored);
      for (var i = 0; i < photos.length; i++) {
        if (photos[i].image != null) continue;
        final image =
            await repository.uploadListingImage(stored.id, photos[i].path);
        photos[i] = FormPhoto(path: image.path, image: image);
      }
      for (final image in [...removed]) {
        await repository.deleteListingImage(image);
        removed.remove(image);
      }
      return stored;
    } finally {
      // Something may have been saved even if a later step failed.
      _refreshAll();
      ref.invalidate(listingDetailsProvider);
      ref.invalidate(similarListingsProvider);
      ref.invalidate(myActiveListingsProvider);
    }
  }

  /// Saves changes to a listing.
  Future<void> updateListing(Listing listing) async {
    await ref.read(marketplaceRepositoryProvider).updateListing(listing);
    _refreshAll();
  }

  /// Marks your listing as sold to [buyerId] (null: outside Hobiverse).
  Future<void> completeListing(String id, String? buyerId) async {
    await ref
        .read(marketplaceRepositoryProvider)
        .completeListing(id, buyerId: buyerId);
    _refreshDeals();
  }

  /// Marks both listings of an accepted swap as done.
  Future<void> completeSwap(String offerId) async {
    await ref.read(marketplaceRepositoryProvider).completeSwap(offerId);
    _refreshDeals();
  }

  // A finished deal changes the item screens and the "Rate" buttons.
  void _refreshDeals() {
    _refreshAll();
    ref.invalidate(listingDetailsProvider);
    ref.invalidate(similarListingsProvider);
    ref.invalidate(myActiveListingsProvider);
    ref.invalidate(pendingReviewProvider);
    ref.invalidate(myPurchasesProvider);
  }

  /// Deletes a listing.
  Future<void> deleteListing(String id) async {
    await ref.read(marketplaceRepositoryProvider).deleteListing(id);
    _refreshAll();
  }

  void _refreshAll() {
    ref.invalidateSelf();
    ref.invalidate(savedListingsProvider);
    ref.invalidate(swapOffersProvider);
    ref.invalidate(myListingsProvider);
  }
}
