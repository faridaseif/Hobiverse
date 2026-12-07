// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/listing.dart';
import 'marketplace_repository_provider.dart';

/// The listings the user saved.
final savedListingsProvider =
    AsyncNotifierProvider<SavedListingsNotifier, List<Listing>>(
        SavedListingsNotifier.new);

/// Loads saved listings and saves or unsaves them.
class SavedListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads the saved listings.
  @override
  Future<List<Listing>> build() {
    return ref.watch(marketplaceRepositoryProvider).getSavedListings();
  }

  /// Saves the listing, or removes it if it is already saved.
  Future<void> toggleSaved(String listingId) async {
    await ref.read(marketplaceRepositoryProvider).toggleSaved(listingId);
    ref.invalidateSelf();
  }
}
