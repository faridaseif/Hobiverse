// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/swap_offer.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/seller_names_provider.dart';
import '../../providers/swap_offers_provider.dart';
import '../deals/rate_button.dart';
import '../details/details_helpers.dart';
import 'status_pill.dart';
import 'swap_item.dart';

/// One offer: the person, both items, the message and the actions.
class SwapOfferCard extends ConsumerStatefulWidget {
  /// Creates the card. [isSent] is true for offers you made.
  const SwapOfferCard({super.key, required this.offer, required this.isSent});

  final SwapOffer offer;
  final bool isSent;

  /// Creates the state that remembers if an answer is being saved.
  @override
  ConsumerState<SwapOfferCard> createState() => _SwapOfferCardState();
}

class _SwapOfferCardState extends ConsumerState<SwapOfferCard> {
  bool _saving = false;

  // Saves the new status and says so if it fails.
  Future<void> _respond(SwapOfferStatus status) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(swapOffersProvider.notifier)
          .respond(widget.offer.id, status);
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
    }
    if (mounted) setState(() => _saving = false);
  }

  // Asks before accepting, because it reserves the items.
  Future<void> _confirmAccept() async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.acceptSwapQuestion),
        content: Text(l10n.acceptSwapWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.accept),
          ),
        ],
      ),
    );
    if (yes == true && mounted) await _respond(SwapOfferStatus.accepted);
  }

  /// Draws the white rounded card.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offer = widget.offer;
    final message = offer.message ?? '';
    // Sent: you want offer.listingId. Received: someone wants yours.
    final theirs = widget.isSent ? offer.listingId : offer.offeredListingId;
    final mine = widget.isSent ? offer.offeredListingId : offer.listingId;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPerson(),
            const SizedBox(height: AppSpacing.md),
            // The other person's item first, then yours.
            Row(
              children: [
                Expanded(
                  child: SwapItem(label: l10n.theirItem, listingId: theirs),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Icon(Icons.swap_horiz, color: AppColors.terracotta),
                ),
                Expanded(
                  child: SwapItem(label: l10n.yourItem, listingId: mine),
                ),
              ],
            ),
            if (message.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(message),
            ],
            ..._buildActions(),
          ],
        ),
      ),
    );
  }

  // The other person's avatar and name, with the status at the end.
  Widget _buildPerson() {
    final l10n = AppLocalizations.of(context)!;
    String? personId = widget.offer.offererId;
    if (widget.isSent) {
      final wanted = ref.watch(listingDetailsProvider(widget.offer.listingId));
      personId = wanted.value?.sellerId;
    }
    final name =
        ref.watch(sellerNamesProvider)[personId] ?? l10n.sellerFallback;

    return Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.sand,
          foregroundColor: AppColors.darkBrown,
          child: Text(name.substring(0, 1)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(name, style: Theme.of(context).textTheme.titleSmall),
        ),
        StatusPill(status: widget.offer.status),
      ],
    );
  }

  // The buttons that fit the tab and the status.
  List<Widget> _buildActions() {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.sm);

    if (widget.offer.status == SwapOfferStatus.accepted) {
      return [
        gap,
        OutlinedButton(
          style: outlinedPillStyle(),
          // TODO(M1): use M4's ChatRepository.openConversation when ready.
          onPressed: () =>
              showMessage(ScaffoldMessenger.of(context), l10n.chatSoon),
          child: Text(l10n.messageSeller),
        ),
        // Appears once the swap is completed and not yet reviewed.
        RateButton(
          listingId: widget.offer.listingId,
          label: l10n.leaveReview,
        ),
      ];
    }
    if (widget.offer.status != SwapOfferStatus.pending) return [];

    if (widget.isSent) {
      return [
        gap,
        TextButton(
          onPressed: _saving ? null : () => _respond(SwapOfferStatus.cancelled),
          child: Text(l10n.cancelOffer),
        ),
      ];
    }
    return [
      gap,
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: outlinedPillStyle(),
              onPressed:
                  _saving ? null : () => _respond(SwapOfferStatus.declined),
              child: Text(l10n.decline),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              label: l10n.accept,
              isLoading: _saving,
              onPressed: _confirmAccept,
            ),
          ),
        ],
      ),
    ];
  }
}
