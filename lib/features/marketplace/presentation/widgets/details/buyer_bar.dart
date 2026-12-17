// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../chat/presentation/screens/chat_entry.dart';
import '../../../data/models/listing.dart';
import '../../providers/current_user_provider.dart';
import '../../providers/offers_provider.dart';
import '../deals/rate_button.dart';
import 'bottom_bar.dart';
import 'details_helpers.dart';
import 'request_sheet.dart';
import 'swap_offer_sheet.dart';

/// Message and Request / Swap, for someone else's listing.
class BuyerBar extends ConsumerWidget {
  /// Creates the bar for [listing].
  const BuyerBar({super.key, required this.listing});

  final Listing listing;

  // For arranging the meetup: opens the chat with the seller about this item.
  void _openChat(BuildContext context, WidgetRef ref) {
    openChatWith(
      context,
      ref,
      otherUserId: listing.sellerId,
      listingId: listing.id,
    );
  }

  // Swaps pick an item to offer. Buying and free items send a request.
  Future<void> _mainAction(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isSwap = listing.type == ListingType.swap;
    try {
      final sent = isSwap
          ? await showSwapOfferSheet(context, listing.id)
          : await showRequestSheet(context, listing);
      if (sent) {
        showMessage(messenger, isSwap ? l10n.offerSent : l10n.requestDelivered);
      }
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
    }
  }

  // The label depends on the type, unless the item is no longer available.
  String _mainLabel(AppLocalizations l10n, bool requested) {
    if (listing.status == ListingStatus.sold) return l10n.completed;
    if (listing.status == ListingStatus.reserved) return l10n.statusReserved;
    if (requested) return l10n.requestSent;
    switch (listing.type) {
      case ListingType.sell:
        return l10n.requestToBuy;
      case ListingType.swap:
        return l10n.offerSwap;
      case ListingType.giveaway:
        return l10n.requestItem;
    }
  }

  /// Draws the two buttons side by side.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final me = ref.watch(currentUserIdProvider);
    final offers = ref.watch(offersProvider).value ?? [];
    // A waiting buy or free request cannot be sent twice.
    final requested = listing.type != ListingType.swap &&
        offers.any((offer) =>
            offer.listingId == listing.id &&
            offer.offererId == me &&
            offer.status == OfferStatus.pending);
    final available = listing.status == ListingStatus.active && !requested;

    return BottomBar(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            style: outlinedPillStyle(),
            onPressed: () => _openChat(context, ref),
            child: Text(l10n.messageSeller),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 3, // the longer label
          // After the deal, the buyer gets "Rate {name}" here.
          child: RateButton(
            listingId: listing.id,
            fallback: AppButton(
              label: _mainLabel(l10n, requested),
              onPressed: available ? () => _mainAction(context) : null,
            ),
          ),
        ),
      ],
    );
  }
}
