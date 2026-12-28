// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/models/listing.dart';
import 'current_user_provider.dart';
import 'listings_provider.dart';
import 'marketplace_repository_provider.dart';

/// The governorate picked in the location pill (1 is Cairo).
final homeGovernorateProvider = NotifierProvider<HomeGovernorateNotifier, int>(
  HomeGovernorateNotifier.new,
);

/// Remembers the picked governorate while the app is open.
class HomeGovernorateNotifier extends Notifier<int> {
  @override
  int build() {
    final profile = ref.watch(
      myProfileProvider.select((profile) => profile.value?.governorateId),
    );
    return profile ?? 1;
  }

  /// Picks another governorate.
  void select(int id) => state = id;
}

/// Listings in the picked governorate, with the same filters as the browse list.
final nearbyListingsProvider =
    AsyncNotifierProvider<NearbyListingsNotifier, List<Listing>>(
  NearbyListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the "Nearby" row.
class NearbyListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads again when the place or the browse list changes.
  @override
  Future<List<Listing>> build() async {
    final me = ref.watch(currentUserIdProvider);
    final place = ref.watch(homeGovernorateProvider);
    ref.watch(listingsProvider);
    final filters = ref.read(listingsProvider.notifier);
    final hobby = filters.hobbyId;
    final all = await ref.watch(marketplaceRepositoryProvider).getListings(
          hobbyIds: hobby == null ? null : [hobby],
          maxPrice: filters.maxPrice,
          type: filters.type,
          governorateId: place,
          searchText: filters.searchText,
        );
    return [
      for (final item in all)
        if (item.sellerId != me) item,
    ];
  }
}
