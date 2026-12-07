// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../data/models/listing.dart';
import 'marketplace_repository_provider.dart';
import 'saved_listings_provider.dart';
import 'swap_offers_provider.dart';

/// The browse list, with its filters.
final listingsProvider = AsyncNotifierProvider<ListingsNotifier, List<Listing>>(
    ListingsNotifier.new);

/// Loads listings and creates, edits or deletes them.
/// Errors from these methods are thrown, so screens can show a SnackBar.
class ListingsNotifier extends AsyncNotifier<List<Listing>> {
  String? hobbyId;
  double? maxPrice;
  ListingType? type;
  int? governorateId;
  String searchText = '';

  /// Loads the listings that match the current filters.
  @override
  Future<List<Listing>> build() {
    final selectedHobby = hobbyId;
    return ref.watch(marketplaceRepositoryProvider).getListings(
          hobbyIds: selectedHobby == null ? null : [selectedHobby],
          maxPrice: maxPrice,
          type: type,
          governorateId: governorateId,
          searchText: searchText,
        );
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

  /// Loads the list again (for pull to refresh).
  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }

  /// Creates a listing and uploads its photos.
  Future<void> createListing(Listing listing,
      {List<String> imagePaths = const []}) async {
    final repository = ref.read(marketplaceRepositoryProvider);
    final saved = await repository.createListing(listing);
    try {
      for (final path in imagePaths) {
        await repository.uploadListingImage(saved.id, path);
      }
    } finally {
      // The listing exists even if a photo failed.
      _refreshAll();
    }
  }

  /// Saves changes to a listing.
  Future<void> updateListing(Listing listing) async {
    await ref.read(marketplaceRepositoryProvider).updateListing(listing);
    _refreshAll();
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
  }
}
