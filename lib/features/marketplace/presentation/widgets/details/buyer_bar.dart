// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import '../deals/rate_button.dart';
import 'bottom_bar.dart';
import 'details_helpers.dart';
import 'swap_offer_sheet.dart';

/// Message and Buy / Swap / Request, for someone else's listing.
class BuyerBar extends StatelessWidget {
  /// Creates the bar for [listing].
  const BuyerBar({super.key, required this.listing});

  final Listing listing;

  // M4's ChatRepository has no openConversation yet, so this only says what
  // would be sent. [firstMessage] is null for the plain "Message" button.
  void _openChat(BuildContext context, [String? firstMessage]) {
    // TODO(M1): call ChatRepository.openConversation(sellerId, listing.id)
    // and put [firstMessage] in the chat.
    final l10n = AppLocalizations.of(context)!;
    showMessage(
      ScaffoldMessenger.of(context),
      firstMessage == null
          ? l10n.chatSoon
          : l10n.chatSoonWithMessage(firstMessage),
    );
  }

  // Swaps open the offer sheet. Buying and requesting happen in the chat.
  Future<void> _mainAction(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    if (listing.type != ListingType.swap) {
      _openChat(
        context,
        listing.type == ListingType.sell
            ? l10n.buyMessage(listing.title)
            : l10n.requestMessage(listing.title),
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      final sent = await showSwapOfferSheet(context, listing.id);
      if (sent) showMessage(messenger, l10n.offerSent);
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
    }
  }

  // The label depends on the type, unless the item is no longer available.
  String _mainLabel(AppLocalizations l10n) {
    if (listing.status == ListingStatus.sold) return l10n.completed;
    if (listing.status == ListingStatus.reserved) return l10n.statusReserved;
    switch (listing.type) {
      case ListingType.sell:
        return l10n.buyNow;
      case ListingType.swap:
        return l10n.offerSwap;
      case ListingType.giveaway:
        return l10n.requestItem;
    }
  }

  /// Draws the two buttons side by side.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final available = listing.status == ListingStatus.active;
    return BottomBar(
      children: [
        Expanded(
          child: OutlinedButton(
            style: outlinedPillStyle(),
            onPressed: () => _openChat(context),
            child: Text(l10n.messageSeller),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          // After the deal, the buyer gets "Rate {name}" here.
          child: RateButton(
            listingId: listing.id,
            fallback: AppButton(
              label: _mainLabel(l10n),
              onPressed: available ? () => _mainAction(context) : null,
            ),
          ),
        ),
      ],
    );
  }
}
