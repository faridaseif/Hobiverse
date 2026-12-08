// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/listing.dart';
import '../providers/my_purchases_provider.dart';
import '../widgets/deals/rate_button.dart';
import '../widgets/marketplace_card.dart';

/// The items you got or are getting from other people. Completed ones have a
/// chip to rate the seller.
class MyPurchasesScreen extends ConsumerWidget {
  /// Creates the screen.
  const MyPurchasesScreen({super.key});

  /// Draws the title bar and the list.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.myPurchases)),
      body: _buildBody(context, ref),
    );
  }

  // Loading, error, empty or the list.
  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(myPurchasesProvider);
    if (purchases.hasError && !purchases.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(myPurchasesProvider));
    }
    // isReloading: the user changed, so never show the old user's items.
    final items = purchases.value;
    if (items == null || purchases.isReloading) return const LoadingState();
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_bag_outlined,
        message: AppLocalizations.of(context)!.noPurchases,
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: items.length,
          itemBuilder: (context, index) => _buildItem(context, items[index]),
        ),
      ),
    );
  }

  // One wide card. Under it: still reserved, or "Rate {seller}".
  Widget _buildItem(BuildContext context, Listing item) {
    return Padding(
      key: ValueKey(item.id),
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: AppSizes.wideCardHeight,
            child: MarketplaceCard(
              listing: item,
              wide: true,
              heroGroup: 'bought',
            ),
          ),
          if (item.status == ListingStatus.reserved)
            Text(
              AppLocalizations.of(context)!.reservedForYou,
              style: Theme.of(context).textTheme.labelMedium,
            )
          else
            RateButton(listingId: item.id, asChip: true),
        ],
      ),
    );
  }
}
