// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../data/models/listing.dart';
import 'marketplace_card.dart';

/// The "Fresh listings" cards: two columns, or a list of wide cards.
class ListingGrid extends StatelessWidget {
  /// Creates the grid. It does not scroll by itself.
  const ListingGrid({super.key, required this.items, required this.asList});

  final List<Listing> items;
  final bool asList;

  /// Builds the list or the grid.
  @override
  Widget build(BuildContext context) {
    if (asList) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: items.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SizedBox(
            height: AppSizes.wideCardHeight,
            child: MarketplaceCard(
              key: ValueKey(items[index].id),
              listing: items[index],
              wide: true,
            ),
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: AppSizes.listingCardHeight,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => MarketplaceCard(
        key: ValueKey(items[index].id),
        listing: items[index],
      ),
    );
  }
}
