// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import '../../../data/models/offer.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/listings_provider.dart';
import '../../providers/marketplace_repository_provider.dart';
import '../../providers/offers_provider.dart';
import '../../screens/create_listing_screen.dart';
import '../deals/buyer_sheet.dart';
import '../deals/rate_button.dart';
import 'bottom_bar.dart';
import 'completed_label.dart';
import 'details_helpers.dart';

/// Edit, finish the deal and delete, for your own listing.
class OwnerBar extends ConsumerStatefulWidget {
  /// Creates the bar for [listing].
  const OwnerBar({super.key, required this.listing});

  final Listing listing;

  /// Creates the state that blocks double taps.
  @override
  ConsumerState<OwnerBar> createState() => _OwnerBarState();
}

class _OwnerBarState extends ConsumerState<OwnerBar> {
  bool _busy = false;

  // The accepted offer this listing is part of, if there is one.
  Offer? _acceptedOffer(List<Offer> offers) {
    final id = widget.listing.id;
    for (final offer in offers) {
      if (offer.status == OfferStatus.accepted &&
          (offer.listingId == id || offer.offeredListingId == id)) {
        return offer;
      }
    }
    return null;
  }

  // Finishes the deal. An accepted offer already says who; otherwise ask.
  Future<void> _complete() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final listings = ref.read(listingsProvider.notifier);
    setState(() => _busy = true);
    try {
      final repository = ref.read(marketplaceRepositoryProvider);
      final accepted = _acceptedOffer(await repository.getOffers());
      if (accepted != null) {
        await listings.completeOffer(accepted.id);
        showMessage(
          messenger,
          accepted.type == OfferType.swap
              ? l10n.markedAsSwapped
              : _doneText(l10n),
        );
      } else if (mounted) {
        // No spinner behind the sheet: nothing is being saved yet.
        setState(() => _busy = false);
        final buyer = await showBuyerSheet(context, widget.listing.id);
        // Null means the sheet was closed without choosing.
        if (buyer != null) {
          if (mounted) setState(() => _busy = true);
          await listings.completeListing(
            widget.listing.id,
            buyer.isEmpty ? null : buyer,
          );
          showMessage(messenger, _doneText(l10n));
        }
      }
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
    }
    if (mounted) setState(() => _busy = false);
  }

  // The button's label depends on the type.
  String _completeLabel(AppLocalizations l10n) {
    switch (widget.listing.type) {
      case ListingType.sell:
        return l10n.markAsSold;
      case ListingType.swap:
        return l10n.markAsSwapped;
      case ListingType.giveaway:
        return l10n.markAsGiven;
    }
  }

  // So does the message after pressing it.
  String _doneText(AppLocalizations l10n) {
    switch (widget.listing.type) {
      case ListingType.sell:
        return l10n.markedAsSold;
      case ListingType.swap:
        return l10n.markedAsSwapped;
      case ListingType.giveaway:
        return l10n.markedAsGiven;
    }
  }

  // Asks first, then deletes and goes back.
  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await _confirmDelete();
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(listingsProvider.notifier)
          .deleteListing(widget.listing.id);
      showMessage(messenger, l10n.listingDeleted);
      if (mounted) {
        ref.invalidate(similarListingsProvider);
        navigator.pop();
      }
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
      if (mounted) setState(() => _busy = false);
    }
  }

  // True if the user pressed Delete in the dialog.
  Future<bool> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteListingQuestion),
        content: Text(l10n.deleteListingWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    return answer ?? false;
  }

  /// Draws the three actions.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = widget.listing.status == ListingStatus.sold;
    final offers = ref.watch(offersProvider).value ?? [];
    final isSwap = _acceptedOffer(offers)?.type == OfferType.swap;
    return BottomBar(
      children: [
        // Only as wide as its text, to leave room for the longer button.
        OutlinedButton(
          style: outlinedPillStyle(),
          onPressed: _busy
              ? null
              : () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CreateListingScreen(listing: widget.listing),
                    ),
                  ),
          child: Text(l10n.edit),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: done
              ? RateButton(
                  listingId: widget.listing.id,
                  fallback: const CompletedLabel(),
                )
              : AppButton(
                  label: isSwap ? l10n.markAsSwapped : _completeLabel(l10n),
                  isLoading: _busy,
                  onPressed: _complete,
                ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor: AppColors.cream,
            foregroundColor: AppColors.darkBrown,
          ),
          tooltip: l10n.deleteListing,
          icon: const Icon(Icons.delete_outline),
          onPressed: _busy ? null : _delete,
        ),
      ],
    );
  }
}
