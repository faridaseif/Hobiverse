// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/hobby_options_provider.dart';
import '../providers/listings_provider.dart';
import '../providers/saved_listings_provider.dart';
import '../widgets/category_section.dart';
import '../widgets/hero_banner.dart';
import '../widgets/listing_grid.dart';
import '../widgets/loading_boxes.dart';
import '../widgets/marketplace_top_bar.dart';
import '../widgets/nearby_section.dart';
import 'create_listing_screen.dart';

/// Browse the marketplace. Everything scrolls together.
class MarketplaceScreen extends ConsumerStatefulWidget {
  /// Creates the browse screen.
  const MarketplaceScreen({super.key});

  /// Creates the state that remembers grid or list.
  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen> {
  bool _asList = false;
  bool _loadingMore = false;

  // Loads everything again.
  Future<void> _refresh() async {
    ref.invalidate(hobbyOptionsProvider);
    ref.invalidate(governorateOptionsProvider);
    ref.invalidate(savedListingsProvider);
    try {
      await ref.read(listingsProvider.notifier).reload();
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // Adds the next page under the list, or says what went wrong.
  Future<void> _loadMore() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _loadingMore = true);
    try {
      await ref.read(listingsProvider.notifier).loadMore();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  // Removes every filter and the search text.
  Future<void> _clearAll() async {
    try {
      await ref.read(listingsProvider.notifier).setFilters();
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // The nearby and fresh sections, or the loading, error or empty state.
  List<Widget> _buildListings(AppLocalizations l10n) {
    final listings = ref.watch(listingsProvider);
    final items = listings.value;

    if (listings.hasError && !listings.isLoading) {
      return [ErrorState(onRetry: _refresh)];
    }
    if (items == null) return const [LoadingBoxes()];
    if (items.isEmpty) {
      return [
        EmptyState(
          icon: Icons.search_off,
          message: l10n.noListings,
          actionLabel: l10n.clearFilters,
          onAction: _clearAll,
        ),
      ];
    }
    return [
      const NearbySection(),
      const SizedBox(height: AppSpacing.lg),
      SectionHeader(
        title: l10n.freshListings,
        trailing: IconButton(
          tooltip: _asList ? l10n.showAsGrid : l10n.showAsList,
          icon: Icon(_asList ? Icons.grid_view : Icons.view_list),
          onPressed: () => setState(() => _asList = !_asList),
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      ListingGrid(items: items, asList: _asList),
      if (ref.read(listingsProvider.notifier).hasMore)
        OutlinedButton.icon(
          onPressed: _loadingMore ? null : _loadMore,
          icon: const Icon(Icons.expand_more),
          label: Text(_loadingMore ? l10n.loadingMore : l10n.showMore),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSizes.fabClearance,
            ),
            // Keeps the page phone-shaped on tablets and in the browser.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.pageWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const MarketplaceTopBar(),
                    gap,
                    const HeroBanner(),
                    gap,
                    const CategorySection(),
                    gap,
                    ..._buildListings(l10n),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: SizedBox(
        height: AppSizes.smallFabHeight,
        child: FloatingActionButton.extended(
          extendedPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
          ),
          extendedIconLabelSpacing: AppSpacing.xs,
          icon: const Icon(Icons.add, size: AppSizes.smallIcon),
          label: Text(l10n.listItem),
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const CreateListingScreen()),
          ),
        ),
      ),
    );
  }
}
