// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/hobby_image.dart';
import '../../../data/models/listing.dart';
import '../../providers/marketplace_repository_provider.dart';
import '../details/details_helpers.dart';

/// A listing on one line: small photo, title and, if wanted, the price.
class ListingSummary extends ConsumerWidget {
  /// Creates the line. [price] is already formatted; null hides it.
  const ListingSummary({
    super.key,
    required this.listing,
    this.price,
    this.onTap,
  });

  final Listing listing;
  final String? price;
  final VoidCallback? onTap;

  /// Draws the tile.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(marketplaceRepositoryProvider);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox.square(
          dimension: DetailsSizes.thumbnail,
          child: HobbyImage(
            path: listing.images.isEmpty
                ? null
                : repository.getImageUrl(listing.images.first.path),
            hobbySlug: '',
          ),
        ),
      ),
      title: Text(listing.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: price == null ? null : Text(price!),
    );
  }
}
