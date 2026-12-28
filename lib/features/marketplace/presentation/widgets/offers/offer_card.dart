// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/user_avatar.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../chat/presentation/screens/chat_entry.dart';
import '../../../../profile/presentation/providers/profile_providers.dart';
import '../../../data/models/offer.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/offers_provider.dart';
import '../../providers/seller_names_provider.dart';
import '../deals/rate_button.dart';
import '../details/details_helpers.dart';
import 'offer_item.dart';
import 'offer_type_label.dart';
import 'requested_item.dart';
import 'status_pill.dart';

/// One offer: the person, the item or items, the message and the actions.
class OfferCard extends ConsumerStatefulWidget {
  /// Creates the card. [isSent] is true for offers you made.
  const OfferCard({super.key, required this.offer, required this.isSent});

  final Offer offer;
  final bool isSent;

  /// Creates the state that remembers if an answer is being saved.
  @override
  ConsumerState<OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends ConsumerState<OfferCard> {
  bool _saving = false;

  // Saves the new status and says so if it fails.
  Future<void> _respond(OfferStatus status) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(offersProvider.notifier).respond(widget.offer.id, status);
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
    }
    if (mounted) setState(() => _saving = false);
  }

  // Asks before accepting: it reserves the item and declines other offers.
  Future<void> _confirmAccept() async {
    final l10n = AppLocalizations.of(context)!;
    final isSwap = widget.offer.type == OfferType.swap;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isSwap ? l10n.acceptSwapQuestion : l10n.acceptRequestQuestion,
        ),
        content: Text(
          isSwap ? l10n.acceptSwapWarning : l10n.acceptRequestWarning,
        ),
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
    if (yes == true && mounted) await _respond(OfferStatus.accepted);
  }

  /// Draws the white rounded card.
  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final message = offer.message ?? '';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPerson(),
            const SizedBox(height: AppSpacing.md),
            _buildItems(),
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

  // A swap shows both items. A request shows one, with the price for buying.
  Widget _buildItems() {
    final l10n = AppLocalizations.of(context)!;
    final offer = widget.offer;
    if (offer.type != OfferType.swap) {
      return RequestedItem(
        listingId: offer.listingId,
        showPrice: offer.type == OfferType.buy,
      );
    }
    // Sent: you want offer.listingId. Received: someone wants yours.
    final theirs = widget.isSent ? offer.listingId : offer.offeredListingId;
    final mine = widget.isSent ? offer.offeredListingId : offer.listingId;
    // The other person's item first, then yours.
    return Row(
      children: [
        Expanded(child: OfferItem(label: l10n.theirItem, listingId: theirs)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: CircleAvatar(
            backgroundColor: AppColors.sand,
            foregroundColor: AppColors.darkBrown,
            child: Icon(Icons.swap_horiz_rounded),
          ),
        ),
        Expanded(child: OfferItem(label: l10n.yourItem, listingId: mine)),
      ],
    );
  }

  // The other person: the seller of a sent offer, the sender of a received
  // one. Null while the listing loads.
  String? _otherPersonId() {
    if (!widget.isSent) return widget.offer.offererId;
    final wanted = ref.watch(listingDetailsProvider(widget.offer.listingId));
    return wanted.value?.sellerId;
  }

  // The other person's avatar and name, then the type and the status.
  Widget _buildPerson() {
    final l10n = AppLocalizations.of(context)!;
    final name = ref.watch(sellerNameProvider(_otherPersonId() ?? '')) ??
        l10n.sellerFallback;

    return Row(
      children: [
        UserAvatar(
          name: name,
          imageUrl: ref.watch(userPhotoProvider(_otherPersonId() ?? '')),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  OfferTypeLabel(type: widget.offer.type),
                  StatusPill(status: widget.offer.status),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // The buttons that fit the tab and the status.
  List<Widget> _buildActions() {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.sm);

    if (widget.offer.status == OfferStatus.accepted) {
      final personId = _otherPersonId();
      return [
        gap,
        OutlinedButton(
          style: outlinedPillStyle(),
          // For arranging the meetup.
          onPressed: personId == null
              ? null
              : () => openChatWith(
                    context,
                    ref,
                    otherUserId: personId,
                    listingId: widget.offer.listingId,
                  ),
          child: Text(l10n.messageSeller),
        ),
        // Appears once the deal is completed and not yet reviewed.
        RateButton(
          listingId: widget.offer.listingId,
          label: l10n.leaveReview,
        ),
      ];
    }
    if (widget.offer.status != OfferStatus.pending) return [];

    if (widget.isSent) {
      return [
        gap,
        TextButton(
          onPressed: _saving ? null : () => _respond(OfferStatus.cancelled),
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
              onPressed: _saving ? null : () => _respond(OfferStatus.declined),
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
