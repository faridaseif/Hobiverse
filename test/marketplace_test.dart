import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/marketplace/data/models/listing.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/listings_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/swap_offers_provider.dart';

void main() {
  test('listing survives toMap and fromMap', () async {
    final repository = MockMarketplaceRepository();
    for (final listing in await repository.getListings()) {
      expect(Listing.fromMap(listing.toMap()).toMap(), listing.toMap());
    }
  });

  test('giveaways cost 0 and swaps have no price', () async {
    final repository = MockMarketplaceRepository();
    for (final listing in await repository.getListings()) {
      if (listing.type == ListingType.giveaway) expect(listing.price, 0);
      if (listing.type == ListingType.swap) expect(listing.price, isNull);
    }
    final free = await repository.getListings(maxPrice: 0);
    expect(free, isNotEmpty);
    expect(free.every((l) => l.type == ListingType.giveaway), isTrue);
  });

  test('accepting a swap reserves both listings', () async {
    final repository = MockMarketplaceRepository();
    await repository.respondToSwapOffer('offer-1', SwapOfferStatus.accepted);
    for (final id in ['listing-4', 'listing-5']) {
      final listing = await repository.getListingById(id);
      expect(listing!.status, ListingStatus.reserved);
    }
    await expectLater(
      repository.respondToSwapOffer('offer-1', SwapOfferStatus.declined),
      throwsException,
    );
  });

  test('only the seller can accept an offer', () async {
    final repository = MockMarketplaceRepository();
    await expectLater(
      repository.respondToSwapOffer('offer-2', SwapOfferStatus.accepted),
      throwsException,
    );
  });

  test('providers reload after filtering and accepting', () async {
    final container = ProviderContainer(overrides: [
      marketplaceRepositoryProvider
          .overrideWithValue(MockMarketplaceRepository()),
    ]);
    addTearDown(container.dispose);
    container.listen(listingsProvider, (previous, next) {});
    container.listen(swapOffersProvider, (previous, next) {});
    final listings = container.read(listingsProvider.notifier);

    await listings.setFilters(type: ListingType.swap);
    var shown = await container.read(listingsProvider.future);
    expect(shown.every((l) => l.type == ListingType.swap), isTrue);
    expect(shown.any((l) => l.id == 'listing-5'), isTrue);

    await container.read(swapOffersProvider.future);
    await container
        .read(swapOffersProvider.notifier)
        .respond('offer-1', SwapOfferStatus.accepted);
    shown = await container.read(listingsProvider.future);
    expect(shown.any((l) => l.id == 'listing-5'), isFalse);
  });
}
