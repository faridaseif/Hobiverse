// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/listing.dart';
import '../providers/saved_listings_provider.dart';
import '../widgets/marketplace_card.dart';

/// The listings you saved. Swipe one away to unsave it.
class SavedListingsScreen extends ConsumerWidget {
  /// Creates the screen.
  const SavedListingsScreen({super.key});

  // Unsaves, then offers to undo.
  Future<void> _unsave(
      BuildContext context, WidgetRef ref, Listing listing) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Kept now, because Undo can be pressed after leaving this screen.
    final saved = ref.read(savedListingsProvider.notifier);

    Future<void> undo() async {
      try {
        await saved.toggleSaved(listing.id);
      } catch (_) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.somethingWentWrong)),
        );
      }
    }

    try {
      await saved.unsave(listing.id);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.removedFromSaved),
          persist: false, // still disappears by itself, despite the button
          action: SnackBarAction(label: l10n.undo, onPressed: undo),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  /// Draws the title bar and the list.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.savedTitle)),
      body: PageWidth(child: _buildBody(context, ref)),
    );
  }

  // Loading, error, empty or the saved cards.
  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedListingsProvider);
    if (saved.hasError && !saved.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(savedListingsProvider));
    }
    final items = saved.value;
    if (items == null) return const LoadingState();
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border,
        message: AppLocalizations.of(context)!.noSavedListings,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      itemBuilder: (_, index) {
        final item = items[index];
        return Padding(
          key: ValueKey(item.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Dismissible(
            key: ValueKey(item.id),
            background: _buildSwipeBackground(AlignmentDirectional.centerStart),
            secondaryBackground:
                _buildSwipeBackground(AlignmentDirectional.centerEnd),
            // The screen's context, which outlives the swiped card.
            onDismissed: (_) => _unsave(context, ref, item),
            child: SizedBox(
              height: AppSizes.wideCardHeight,
              child: MarketplaceCard(
                listing: item,
                wide: true,
                heroGroup: 'saved',
              ),
            ),
          ),
        );
      },
    );
  }

  // Terracotta with a broken heart, on the side the swipe started from.
  Widget _buildSwipeBackground(AlignmentDirectional alignment) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.terracotta,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: const Icon(Icons.heart_broken, color: AppColors.white),
    );
  }
}
