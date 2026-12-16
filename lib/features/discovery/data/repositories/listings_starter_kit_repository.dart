// Owner: M3.
import '../../../marketplace/data/models/listing.dart';
import '../../../marketplace/data/repositories/listings_repository.dart';
import '../models/starter_item.dart';
import '../models/starter_kit.dart';
import 'hobbies_repository.dart';
import 'starter_kit_repository.dart';

/// Builds kits from the guide's starter items and M1's listings contract.
/// A kit is never stored, so there is no separate mock and Supabase version:
/// it uses whichever hobbies and listings repositories the app is using.
class ListingsStarterKitRepository implements StarterKitRepository {
  /// Creates the builder. [currentUserId] skips your own listings.
  ListingsStarterKitRepository({
    required this.hobbies,
    required this.listings,
    required this.currentUserId,
  });

  final HobbiesRepository hobbies;
  final ListingsRepository listings;
  final String Function() currentUserId;

  @override
  Future<StarterKit> buildKit({
    required String hobbyId,
    required double budget,
  }) async {
    final guide = await hobbies.getGuide(hobbyId);
    if (guide == null) {
      return StarterKit(hobbyId: hobbyId, budget: budget, lines: []);
    }

    // maxPrice keeps giveaways (price 0) and drops swaps (no price).
    final found = await listings.getListings(
      hobbyIds: [hobbyId],
      maxPrice: budget,
      limit: 50,
    );
    final me = currentUserId();
    final available = <Listing>[
      for (final listing in found)
        if (listing.sellerId != me) listing,
    ];
    // Cheapest first, so each item gets the best deal.
    available.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));

    var left = budget;
    final lines = <KitLine>[];
    for (final item in StarterItem.essentialsFirst(guide.starterItems)) {
      Listing? pick;
      for (final listing in available) {
        final price = listing.price ?? 0;
        final text = '${listing.title} ${listing.description}';
        if (price <= left && item.matches(text)) {
          pick = listing;
          break;
        }
      }
      if (pick != null) {
        available.remove(pick); // one listing covers one item only
        left -= pick.price ?? 0;
      }
      lines.add(KitLine(item: item, listing: pick));
    }
    return StarterKit(hobbyId: hobbyId, budget: budget, lines: lines);
  }
}
