// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/listing.dart';
import '../providers/my_listings_provider.dart';
import '../widgets/deals/rate_button.dart';
import '../widgets/marketplace_card.dart';
import 'create_listing_screen.dart';

/// Your own listings, in Active, Reserved and Completed tabs.
class MyListingsScreen extends ConsumerWidget {
  /// Creates the screen.
  const MyListingsScreen({super.key});

  /// Draws the title bar, the tabs and one list per tab.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myListings),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.statusActive),
              Tab(text: l10n.statusReserved),
              Tab(text: l10n.completed),
            ],
          ),
        ),
        body: PageWidth(child: _buildBody(context, ref)),
      ),
    );
  }

  // Loading, error or the three tabs.
  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myListingsProvider);
    if (mine.hasError && !mine.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(myListingsProvider));
    }
    final items = mine.value;
    if (items == null) return const LoadingState();

    return TabBarView(
      children: [
        _buildTab(context, items, ListingStatus.active),
        _buildTab(context, items, ListingStatus.reserved),
        _buildTab(context, items, ListingStatus.sold),
      ],
    );
  }

  // The listings with one status, as wide cards.
  Widget _buildTab(
      BuildContext context, List<Listing> all, ListingStatus status) {
    final l10n = AppLocalizations.of(context)!;
    if (all.isEmpty) {
      return EmptyState(
        icon: Icons.sell_outlined,
        message: l10n.noListingsOfMine,
        actionLabel: l10n.listItem,
        onAction: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(builder: (_) => const CreateListingScreen()),
        ),
      );
    }
    final items = all.where((item) => item.status == status).toList();
    if (items.isEmpty) return EmptyState(message: l10n.nothingInTab);

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          key: ValueKey(items[index].id),
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: AppSizes.wideCardHeight,
              child: MarketplaceCard(
                listing: items[index],
                wide: true,
                heroGroup: 'mine',
              ),
            ),
            if (status == ListingStatus.sold)
              RateButton(listingId: items[index].id, asChip: true),
          ],
        ),
      ),
    );
  }
}
