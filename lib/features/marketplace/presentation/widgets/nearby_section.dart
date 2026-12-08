// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/nearby_listings_provider.dart';
import 'marketplace_card.dart';

/// "Nearby in Cairo": a row of cards that scrolls sideways.
class NearbySection extends ConsumerWidget {
  /// Creates the section.
  const NearbySection({super.key});

  /// Draws the title and the row, or a short note if there is nothing.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final placeId = ref.watch(homeGovernorateProvider);
    var placeName = '';
    for (final place in ref.watch(governorateOptionsProvider).value ?? []) {
      if (place.id == placeId) {
        placeName = isArabic ? place.nameAr : place.nameEn;
      }
    }
    final nearby = ref.watch(nearbyListingsProvider);
    final items = nearby.value ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.nearbyIn(placeName)),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty && nearby.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (items.isEmpty && nearby.hasError)
          Text(l10n.somethingWentWrong)
        else if (items.isEmpty)
          Text(l10n.nothingNearby)
        else
          SizedBox(
            height: AppSizes.listingCardHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: SizedBox(
                  width: AppSizes.listingCardWidth,
                  child: MarketplaceCard(
                    key: ValueKey(items[index].id),
                    listing: items[index],
                    heroGroup: 'nearby',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
