// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/hobby_image.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/marketplace_repository_provider.dart';
import '../../providers/offers_provider.dart';
import 'details_helpers.dart';

/// Opens the swap offer form. Returns true if an offer was sent.
Future<bool> showSwapOfferSheet(BuildContext context, String listingId) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    clipBehavior: Clip.antiAlias,
    builder: (_) => FractionallySizedBox(
      heightFactor: DetailsSizes.offerSheetHeight,
      // Its own messenger, so errors show on top of the sheet.
      child: ScaffoldMessenger(child: SwapOfferSheet(listingId: listingId)),
    ),
  );
  return sent ?? false;
}

/// Pick one of your listings, add a message and send the offer.
class SwapOfferSheet extends ConsumerStatefulWidget {
  /// Creates the form for the listing you want.
  const SwapOfferSheet({super.key, required this.listingId});

  final String listingId;

  /// Creates the state with the choice and the message.
  @override
  ConsumerState<SwapOfferSheet> createState() => _SwapOfferSheetState();
}

class _SwapOfferSheetState extends ConsumerState<SwapOfferSheet> {
  final _message = TextEditingController();
  String? _chosenId;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  // Sends the offer and closes the sheet. [messenger] belongs to the sheet.
  Future<void> _send(ScaffoldMessengerState messenger) async {
    final l10n = AppLocalizations.of(context)!;
    final mine = ref.read(myActiveListingsProvider).value ?? [];
    if (mine.isNotEmpty && _chosenId == null) {
      showMessage(messenger, l10n.chooseItemFirst);
      return;
    }
    setState(() => _sending = true);
    try {
      final text = _message.text.trim();
      await ref.read(offersProvider.notifier).sendOffer(
            listingId: widget.listingId,
            type: OfferType.swap,
            offeredListingId: _chosenId,
            message: text.isEmpty ? null : text,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showMessage(messenger, errorText(l10n, e));
    }
  }

  /// Draws the title, the choices, the message and the button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = ref.watch(myActiveListingsProvider);

    return Scaffold(
      body: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: l10n.chooseItemToOffer,
                trailing: const CloseButton(),
              ),
              Expanded(child: _buildChoices(mine)),
              TextField(
                controller: _message,
                maxLines: 2,
                decoration: InputDecoration(hintText: l10n.offerMessage),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.sendOffer,
                isLoading: _sending,
                onPressed: mine.hasValue
                    ? () => _send(ScaffoldMessenger.of(context))
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Loading, error, empty or my listings with radio buttons.
  Widget _buildChoices(AsyncValue<List<Listing>> mine) {
    if (mine.isLoading && !mine.hasValue) return const LoadingState();
    if (mine.hasError) {
      return ErrorState(
        onRetry: () => ref.invalidate(myActiveListingsProvider),
      );
    }
    final items = mine.value ?? [];
    if (items.isEmpty) {
      return Center(
        child: Text(AppLocalizations.of(context)!.noItemsToOffer),
      );
    }
    return RadioGroup<String>(
      groupValue: _chosenId,
      onChanged: (id) => setState(() => _chosenId = id),
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) => _buildChoice(items[index]),
      ),
    );
  }

  // One of my listings: radio, title and photo.
  Widget _buildChoice(Listing item) {
    final repository = ref.read(marketplaceRepositoryProvider);
    return RadioListTile<String>(
      value: item.id,
      contentPadding: EdgeInsets.zero,
      title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      secondary: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox.square(
          dimension: DetailsSizes.thumbnail,
          child: HobbyImage(
            path: item.images.isEmpty
                ? null
                : repository.getImageUrl(item.images.first.path),
            hobbySlug: '',
          ),
        ),
      ),
    );
  }
}
