// Owner: M4. The item comes from M1's provider and opens M1's screen.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../marketplace/presentation/providers/listing_details_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../../marketplace/presentation/screens/listing_details_screen.dart';

/// The item a chat is about: photo, title and price tag. Tapping it opens the
/// listing. Hidden while it loads or when the listing was deleted.
class ListingStrip extends ConsumerWidget {
  /// Creates the strip.
  const ListingStrip({super.key, required this.listingId});

  final String listingId;

  /// Draws the card under the chat's title.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(listingDetailsProvider(listingId)).value;
    if (item == null) return const SizedBox.shrink();
    final repository = ref.read(marketplaceRepositoryProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ListingDetailsScreen(listing: item),
          ),
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppSizes.patch,
              child: HobbyImage(
                path: item.images.isEmpty
                    ? null
                    : repository.getImageUrl(item.images.first.path),
                hobbySlug: '',
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.aboutListing(item.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    PriceTag(type: item.type, price: item.price),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
