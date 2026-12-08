// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import '../../providers/offers_provider.dart';
import '../offers/listing_summary.dart';
import 'details_helpers.dart';

/// Opens the request form for a sale or giveaway. Returns true if sent.
Future<bool> showRequestSheet(BuildContext context, Listing listing) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => RequestSheet(listing: listing),
  );
  return sent ?? false;
}

/// The item, an optional message and "Send request".
class RequestSheet extends ConsumerStatefulWidget {
  /// Creates the form.
  const RequestSheet({super.key, required this.listing});

  final Listing listing;

  /// Creates the state that holds the message.
  @override
  ConsumerState<RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends ConsumerState<RequestSheet> {
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  // Sends the request and closes. An error stays visible in the sheet.
  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final text = _message.text.trim();
      await ref.read(offersProvider.notifier).sendOffer(
            listingId: widget.listing.id,
            type: widget.listing.type == ListingType.sell
                ? OfferType.buy
                : OfferType.free,
            message: text.isEmpty ? null : text,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = errorText(l10n, e);
      });
    }
  }

  /// Draws the form above the keyboard.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListingSummary(
                listing: widget.listing,
                price: priceText(l10n, widget.listing.price),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _message,
                maxLength: 300,
                maxLines: 3,
                decoration: InputDecoration(hintText: l10n.offerMessage),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.sendRequest,
                isLoading: _sending,
                onPressed: _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
