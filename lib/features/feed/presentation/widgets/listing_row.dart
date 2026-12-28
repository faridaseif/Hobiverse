// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../marketplace/data/models/listing.dart';
import '../../../marketplace/presentation/widgets/marketplace_card.dart';

/// A titled row of marketplace cards that scrolls sideways.
class ListingRow extends StatelessWidget {
  /// Creates the row from a provider's [listings] state.
  const ListingRow({
    super.key,
    required this.title,
    required this.listings,
    required this.emptyMessage,
    required this.heroGroup,
    this.trailing,
  });

  final String title;
  final AsyncValue<List<Listing>> listings;
  final String emptyMessage;
  final String heroGroup; // keeps photo animations apart between rows
  final Widget? trailing;

  // The cards, or a spinner, an error line or the empty line.
  Widget _buildContent(AppLocalizations l10n) {
    final items = listings.value ?? [];
    if (items.isEmpty && listings.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty && listings.hasError) {
      return Text(l10n.somethingWentWrong);
    }
    if (items.isEmpty) return Text(emptyMessage);

    return SizedBox(
      height: AppSizes.listingCardHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
          child: SizedBox(
            width: AppSizes.listingCardWidth,
            child: MarketplaceCard(
              key: ValueKey(items[index].id),
              listing: items[index],
              heroGroup: heroGroup,
            ),
          ),
        ),
      ),
    );
  }

  /// Draws the header and the row.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, trailing: trailing),
        const SizedBox(height: AppSpacing.md),
        _buildContent(l10n),
      ],
    );
  }
}
