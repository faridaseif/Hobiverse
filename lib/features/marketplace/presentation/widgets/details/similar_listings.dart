// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import '../../providers/listing_details_provider.dart';
import '../marketplace_card.dart';

/// "More like this": other listings of the same hobby.
class SimilarListings extends ConsumerWidget {
  /// Creates the row for [listing].
  const SimilarListings({super.key, required this.listing});

  final Listing listing;

  /// Draws the title and the row, or nothing when there are no others.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final similar = ref.watch(similarListingsProvider(listing.hobbyId));
    final items = [
      for (final item in similar.value ?? <Listing>[])
        if (item.id != listing.id) item,
    ];
    final loading = similar.isLoading && !similar.hasValue;
    if (items.isEmpty && !loading && !similar.hasError) {
      return const SizedBox.shrink();
    }

    Widget content = _buildRow(items);
    if (loading) content = const LoadingState();
    if (similar.hasError) {
      content = ErrorState(
        onRetry: () => ref.invalidate(similarListingsProvider(listing.hobbyId)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: AppLocalizations.of(context)!.moreLikeThis),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(height: AppSizes.listingCardHeight, child: content),
      ],
    );
  }

  // The cards, scrolling sideways.
  Widget _buildRow(List<Listing> items) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        child: SizedBox(
          width: AppSizes.listingCardWidth,
          child: MarketplaceCard(
            key: ValueKey(items[index].id),
            listing: items[index],
            heroGroup: 'more-${listing.id}',
          ),
        ),
      ),
    );
  }
}
