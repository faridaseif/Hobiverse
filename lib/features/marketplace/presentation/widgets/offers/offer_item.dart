// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/hobby_image.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/marketplace_repository_provider.dart';
import '../../screens/listing_details_screen.dart';

/// One side of a swap: a photo and title that open the item's details.
class OfferItem extends ConsumerWidget {
  /// Creates the side. [listingId] is null when no item was offered.
  const OfferItem({super.key, required this.label, required this.listingId});

  final String label;
  final String? listingId;

  /// Loads the listing and draws it.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final id = listingId;
    final details = id == null ? null : ref.watch(listingDetailsProvider(id));
    final item = details?.value;
    final failed = details != null && details.hasError && !details.isLoading;

    var title = item?.title ?? '';
    if (id == null) title = l10n.noItemOffered;
    if (details != null && details.hasValue && item == null) {
      title = l10n.listingGone;
    }
    if (failed) title = '${l10n.somethingWentWrong} ${l10n.tryAgain}';

    String? imagePath;
    if (item != null && item.images.isNotEmpty) {
      imagePath = ref
          .read(marketplaceRepositoryProvider)
          .getImageUrl(item.images.first.path);
    }

    VoidCallback? onTap;
    if (failed) onTap = () => ref.invalidate(listingDetailsProvider(id!));
    if (item != null) {
      // Opens the details above the bottom navigation bar.
      onTap = () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (_) => ListingDetailsScreen(listing: item),
            ),
          );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.labelSmall),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AspectRatio(
              aspectRatio: 1,
              child: details != null && details.isLoading && item == null
                  ? const Center(child: CircularProgressIndicator())
                  : HobbyImage(path: imagePath, hobbySlug: ''),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // Always two lines high, so both sides line up.
          Text(
            title,
            style: theme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
