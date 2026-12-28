// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/offer.dart';
import '../providers/current_user_provider.dart';
import '../providers/offers_provider.dart';
import '../widgets/offers/offer_card.dart';

/// Your buy, swap and free offers, in Received and Sent tabs.
class MyOffersScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const MyOffersScreen({super.key});

  /// Creates the state that loads the offers again.
  @override
  ConsumerState<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends ConsumerState<MyOffersScreen> {
  // Nobody is told when a deal is completed, so opening the screen looks for
  // changes. The offers that were loaded before stay visible meanwhile.
  @override
  void initState() {
    super.initState();
    if (!ref.read(offersProvider).hasValue) return; // it is loading now
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(offersProvider);
    });
  }

  /// Draws the title bar, the tabs and one list per tab.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myOffers),
          // DEV ONLY: remove when login is ready
          bottom: TabBar(
            tabs: [Tab(text: l10n.received), Tab(text: l10n.sent)],
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  // Loading, error or the two tabs.
  Widget _buildBody() {
    final l10n = AppLocalizations.of(context)!;
    final offers = ref.watch(offersProvider);
    final me = ref.watch(currentUserIdProvider);
    if (offers.hasError && !offers.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(offersProvider));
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
    List<Offer> offers, {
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
            child: OfferCard(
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
