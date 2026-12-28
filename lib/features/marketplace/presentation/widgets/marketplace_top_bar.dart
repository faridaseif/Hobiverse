// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/location_pill.dart';
import '../../../../core/widgets/pill_switcher.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/listings_provider.dart';
import '../providers/nearby_listings_provider.dart';
import 'filter_sheet.dart';
import 'governorate_sheet.dart';
import 'search_bar_row.dart';

/// The title and buttons, the search with the place, and the type switcher.
class MarketplaceTopBar extends ConsumerWidget {
  /// Creates the top bar.
  const MarketplaceTopBar({super.key});

  // The segments, in order. null means "All".
  static const _types = [
    null,
    ListingType.sell,
    ListingType.swap,
    ListingType.giveaway,
  ];

  // Shows one listing type.
  Future<void> _selectType(WidgetRef ref, ListingType? type) async {
    try {
      await ref.read(listingsProvider.notifier).setType(type);
    } catch (_) {
      // The listings area shows the error.
    }
  }

  /// Draws the three rows.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = ref.watch(governorateOptionsProvider).value ?? [];
    final placeId = ref.watch(homeGovernorateProvider);
    var placeName = l10n.governorate;
    for (final place in places) {
      if (place.id == placeId) {
        placeName = isArabic ? place.nameAr : place.nameEn;
      }
    }
    ref.watch(listingsProvider); // rebuild when the filters change
    final listings = ref.read(listingsProvider.notifier);
    final hasFilters =
        listings.maxPrice != null || listings.governorateId != null;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.marketplace,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.filters,
              icon: Badge(
                isLabelVisible: hasFilters,
                child: const Icon(Icons.tune),
              ),
              onPressed: () => showFilterSheet(context),
            ),
            const ThemeToggleButton(),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            const Expanded(child: SearchBarRow()),
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.placePillWidth,
              ),
              child: LocationPill(
                label: placeName,
                onTap: () => showGovernorateSheet(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PillSwitcher(
          labels: [
            l10n.allHobbies,
            l10n.sellShort,
            l10n.priceSwap,
            l10n.priceFree,
          ],
          selectedIndex: _types.indexOf(listings.type),
          onSelected: (index) => _selectType(ref, _types[index]),
        ),
      ],
    );
  }
}
