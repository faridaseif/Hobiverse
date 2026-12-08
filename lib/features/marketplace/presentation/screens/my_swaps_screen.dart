// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/swap_offer.dart';
import '../providers/current_user_provider.dart';
import '../providers/marketplace_repository_provider.dart';
import '../providers/swap_offers_provider.dart';
import '../widgets/dev_user_switcher.dart';
import '../widgets/swaps/swap_offer_card.dart';

/// Your swap offers, in Received and Sent tabs.
class MySwapsScreen extends ConsumerWidget {
  /// Creates the screen.
  const MySwapsScreen({super.key});

  /// Draws the title bar, the tabs and one list per tab.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.mySwaps),
          // DEV ONLY: remove when login is ready
          actions: const [if (useMockMarketplace) DevUserSwitcher()],
          bottom: TabBar(
            tabs: [Tab(text: l10n.received), Tab(text: l10n.sent)],
          ),
        ),
        body: _buildBody(context, ref),
      ),
    );
  }

  // Loading, error or the two tabs.
  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final offers = ref.watch(swapOffersProvider);
    final me = ref.watch(currentUserIdProvider);
    if (offers.hasError && !offers.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(swapOffersProvider));
    }
    // isReloading: the user changed, so never show the old user's offers.
    final items = offers.value;
    if (items == null || offers.isReloading) return const LoadingState();

    return TabBarView(
      children: [
        _buildTab(
          items.where((offer) => offer.offererId != me).toList(),
          isSent: false,
          emptyText: l10n.noOffersReceived,
        ),
        _buildTab(
          items.where((offer) => offer.offererId == me).toList(),
          isSent: true,
          emptyText: l10n.noOffersSent,
        ),
      ],
    );
  }

  // The offers of one tab, or its empty state.
  Widget _buildTab(
    List<SwapOffer> offers, {
    required bool isSent,
    required String emptyText,
  }) {
    if (offers.isEmpty) {
      return EmptyState(icon: Icons.swap_horiz, message: emptyText);
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: offers.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SwapOfferCard(
              key: ValueKey(offers[index].id),
              offer: offers[index],
              isSent: isSent,
            ),
          ),
        ),
      ),
    );
  }
}
