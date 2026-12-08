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
import '../providers/marketplace_repository_provider.dart';
import '../providers/nearby_listings_provider.dart';
import '../screens/marketplace_profile_entry.dart';
import 'dev_user_switcher.dart';
import 'filter_sheet.dart';
import 'governorate_sheet.dart';

/// The title and buttons, the location pill and the type switcher.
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

  // DEV ONLY: move to profile
  Widget _buildProfileMenu(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<void Function(BuildContext)>(
      icon: const Icon(Icons.more_vert),
      onSelected: (open) => open(context),
      itemBuilder: (_) => [
        PopupMenuItem(value: openMyListings, child: Text(l10n.myListings)),
        PopupMenuItem(value: openSavedListings, child: Text(l10n.savedTitle)),
        PopupMenuItem(value: openMyOffers, child: Text(l10n.myOffers)),
        PopupMenuItem(value: openMyPurchases, child: Text(l10n.myPurchases)),
      ],
    );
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
                  style: Theme.of(context).textTheme.headlineSmall,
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
            // DEV ONLY: remove when login is ready
            if (useMockMarketplace) const DevUserSwitcher(),
            _buildProfileMenu(context), // DEV ONLY: move to profile
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Flexible(
              child: LocationPill(
                label: placeName,
                onTap: () => showGovernorateSheet(context),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const ThemeToggleButton(),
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
