// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/models/listing.dart';
import 'marketplace_card.dart';

/// The "Fresh listings" cards: two columns or more, or a
/// list of wide cards.
class ListingGrid extends StatelessWidget {
  /// Creates the grid. It does not scroll by itself.
  const ListingGrid({super.key, required this.items, required this.asList});

  final List<Listing> items;
  final bool asList;

  /// Builds the list or the grid, with as many columns as fit.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => _buildCards(
        context,
        columnsFor(box.maxWidth, AppSizes.gridTileWidth, least: 2),
      ),
    );
  }

  // The list, or [columns] columns beside each other.
  Widget _buildCards(BuildContext context, int columns) {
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < columns; column++) ...[
          if (column > 0) const SizedBox(width: AppSpacing.md),
          Expanded(child: _buildColumn(context, column, columns)),
        ],
      ],
    );
  }

  // Every [columns]th item, tall and short in turn, so they are staggered.
  Widget _buildColumn(BuildContext context, int first, int columns) {
    final scaler = MediaQuery.textScalerOf(context);
    return Column(
      children: [
        for (var i = first; i < items.length; i += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SizedBox(
              height: scaler.scale(
                (i ~/ columns + first).isEven
                    ? AppSizes.tallCardHeight
                    : AppSizes.shortCardHeight,
              ),
              child: MarketplaceCard(
                key: ValueKey(items[i].id),
                listing: items[i],
              ),
            ),
          ),
      ],
    );
  }
}
