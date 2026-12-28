// CONTRACT for marketplace. Owner: M1.
// Other members use ONLY this interface, never the tables directly.
import '../../../../core/constants/enums.dart';
import '../models/listing.dart';
import '../models/listing_image.dart';

/// Read access to listings for other features (for example M3's starter kits).
abstract class ListingsRepository {
  /// Active listings, newest first. Every filter is optional.
  /// [offset] skips the ones already loaded, to get the next page.
  /// A [maxPrice] filter keeps giveaways (price 0) and drops swaps (no price).
  Future<List<Listing>> getListings({
    List<String>? hobbyIds,
    double? maxPrice,
    ListingType? type,
    int? governorateId,
    String? searchText,
    String? sellerId,
    int limit = 20,
    int offset = 0,
  });

  /// The web address of a listing photo, from its [ListingImage.path].
  String getImageUrl(String path);
}
