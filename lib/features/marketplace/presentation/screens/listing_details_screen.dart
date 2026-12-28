// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/stamp.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/listing.dart';
import '../providers/current_user_provider.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/hobby_options_provider.dart';
import '../providers/listing_details_provider.dart';
import '../providers/marketplace_repository_provider.dart';
import '../widgets/details/buyer_bar.dart';
import '../widgets/details/details_header.dart';
import '../widgets/details/details_helpers.dart';
import '../widgets/details/item_details_card.dart';
import '../widgets/details/owner_bar.dart';
import '../widgets/details/photo_buttons.dart';
import '../widgets/details/photo_gallery.dart';
import '../widgets/details/seller_card.dart';
import '../widgets/details/similar_listings.dart';
import '../widgets/details/swap_wanted_box.dart';

/// One listing: photos, details, seller and the actions at the bottom.
class ListingDetailsScreen extends ConsumerWidget {
  /// Creates the screen. [heroTag] matches the photo of the tapped card.
  const ListingDetailsScreen({super.key, required this.listing, this.heroTag});

  final Listing listing;
  final String? heroTag;

  /// Shows the tapped listing at once, then the latest copy of it.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(listingDetailsProvider(listing.id));
    if (details.hasError && !details.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          onRetry: () => ref.invalidate(listingDetailsProvider(listing.id)),
        ),
      );
    }
    if (details.hasValue && details.value == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.search_off,
          message: AppLocalizations.of(context)!.listingGone,
        ),
      );
    }

    final item = details.value ?? listing;
    final isOwner = item.sellerId == ref.watch(currentUserIdProvider);

    // The actions wait until the latest copy has arrived.
    Widget bar = const LinearProgressIndicator();
    if (details.hasValue) {
      bar = isOwner ? OwnerBar(listing: item) : BuyerBar(listing: item);
    }

    final wide = MediaQuery.sizeOf(context).width >= AppSizes.twoPanels;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wide ? AppSizes.widePageWidth : AppSizes.pageWidth,
          ),
          child: _buildPage(context, ref, item, isOwner, wide),
        ),
      ),
      bottomNavigationBar: bar,
    );
  }

  // The photos, with the cream sheet sliding over their bottom edge, or
  // beside them when [wide].
  Widget _buildPage(BuildContext context, WidgetRef ref, Listing item,
      bool isOwner, bool wide) {
    final photoHeight =
        MediaQuery.sizeOf(context).height * DetailsSizes.photoFraction;
    final repository = ref.read(marketplaceRepositoryProvider);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var hobbySlug = '';
    var hobbyName = '';
    var placeName = '';
    for (final hobby in ref.watch(hobbyOptionsProvider).value ?? []) {
      if (hobby.id != item.hobbyId) continue;
      hobbySlug = hobby.slug;
      hobbyName = isArabic ? hobby.nameAr : hobby.nameEn;
    }
    for (final place in ref.watch(governorateOptionsProvider).value ?? []) {
      if (place.id == item.governorateId) {
        placeName = isArabic ? place.nameAr : place.nameEn;
      }
    }

    final photos = Stack(
      fit: StackFit.expand,
      children: [
        PhotoGallery(
          heroTag: heroTag,
          hobbySlug: hobbySlug,
          paths: [
            for (final image in item.images) repository.getImageUrl(image.path),
          ],
        ),
        if (item.status != ListingStatus.active)
          Center(
            child: Stamp(
              label: item.status == ListingStatus.reserved
                  ? AppLocalizations.of(context)!.statusReserved
                  : AppLocalizations.of(context)!.dealDone,
              color: AppColors.terracottaDark,
            ),
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: PhotoButtons(listing: item),
        ),
      ],
    );
    final sections = [
      DetailsHeader(
        listing: item,
        placeName: placeName,
        isOwner: isOwner,
      ),
      SellerCard(sellerId: item.sellerId, showFollow: !isOwner),
      if (item.type == ListingType.swap && (item.swapFor ?? '').isNotEmpty)
        SwapWantedBox(swapFor: item.swapFor!),
      ItemDetailsCard(
        listing: item,
        hobbyName: hobbyName,
        hobbySlug: hobbySlug,
        placeName: placeName,
      ),
      SimilarListings(listing: item),
    ];

    // Beside each other on a tablet or a phone held sideways.
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: photos),
          Expanded(
            child: SafeArea(
              child: SingleChildScrollView(
                child: _buildSheet(context, children: sections),
              ),
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Stack(
        children: [
          SizedBox(height: photoHeight, child: photos),
          Padding(
            padding: EdgeInsets.only(
              top: photoHeight - DetailsSizes.sheetRadius,
            ),
            child: _buildSheet(context, children: sections),
          ),
        ],
      ),
    );
  }

  // The cream container with rounded top corners and space between sections.
  Widget _buildSheet(BuildContext context, {required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DetailsSizes.sheetRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children) ...[
            child,
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
