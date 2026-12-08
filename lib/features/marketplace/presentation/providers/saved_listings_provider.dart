// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/listing.dart';
import 'current_user_provider.dart';
import 'marketplace_repository_provider.dart';

/// The listings the user saved.
final savedListingsProvider =
    AsyncNotifierProvider<SavedListingsNotifier, List<Listing>>(
        SavedListingsNotifier.new,
        // No automatic retries: the screen shows an error with a retry button.
        retry: (count, error) => null);

/// Loads saved listings and saves or unsaves them.
class SavedListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads the saved listings.
  @override
  Future<List<Listing>> build() {
    ref.watch(currentUserIdProvider); // reload for another user
    return ref.watch(marketplaceRepositoryProvider).getSavedListings();
  }

  /// Saves the listing, or removes it if it is already saved.
  Future<void> toggleSaved(String listingId) async {
    await ref.read(marketplaceRepositoryProvider).toggleSaved(listingId);
    ref.invalidateSelf();
  }

  /// Unsaves a swiped-away listing. It leaves the list at once, because a
  /// Dismissible must not stay on screen while the repository works.
  Future<void> unsave(String listingId) async {
    state = AsyncData([
      for (final item in state.value ?? <Listing>[])
        if (item.id != listingId) item,
    ]);
    try {
      await ref.read(marketplaceRepositoryProvider).toggleSaved(listingId);
    } finally {
      ref.invalidateSelf(); // brings the card back if unsaving failed
    }
  }
}
