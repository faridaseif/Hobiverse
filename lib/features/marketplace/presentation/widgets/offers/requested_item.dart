// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/loading_state.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/listing_details_provider.dart';
import '../../screens/listing_details_screen.dart';
import '../details/details_helpers.dart';
import 'listing_summary.dart';

/// The item of a buy or free request. Tapping it opens the details.
class RequestedItem extends ConsumerWidget {
  /// Creates the line. [showPrice] is for buy requests.
  const RequestedItem({
    super.key,
    required this.listingId,
    required this.showPrice,
  });

  final String listingId;
  final bool showPrice;

  /// Loads the listing: spinner, error, gone or the summary.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final details = ref.watch(listingDetailsProvider(listingId));
    if (details.hasError && !details.isLoading) {
      return ListTile(
        title: Text('${l10n.somethingWentWrong} ${l10n.tryAgain}'),
        onTap: () => ref.invalidate(listingDetailsProvider(listingId)),
      );
    }
    final item = details.value;
    if (item == null) {
      if (details.isLoading) return const LoadingState();
      return ListTile(title: Text(l10n.listingGone));
    }
    return ListingSummary(
      listing: item,
      price: showPrice ? priceText(l10n, item.price) : null,
      // Opens the details above the bottom navigation bar.
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => ListingDetailsScreen(listing: item),
        ),
      ),
    );
  }
}
