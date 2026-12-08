// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/deal_providers.dart';
import '../../providers/seller_names_provider.dart';
import '../details/details_helpers.dart';
import 'review_sheet.dart';

/// Opens the review form while you have not reviewed a deal, and shows
/// [fallback] otherwise.
class RateButton extends ConsumerWidget {
  /// Creates a "Rate {name}" pill, or a small chip when [asChip] is true.
  /// A [label] replaces the "Rate {name}" text.
  const RateButton({
    super.key,
    required this.listingId,
    this.asChip = false,
    this.label,
    this.fallback = const SizedBox.shrink(),
  });

  final String listingId;
  final bool asChip;
  final String? label;
  final Widget fallback;

  // Shows the form, then confirms with a SnackBar.
  Future<void> _rate(
      BuildContext context, PendingReview deal, String name) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final sent = await showReviewSheet(
      context,
      deal: deal,
      listingId: listingId,
      name: name,
    );
    if (sent) showMessage(messenger, l10n.reviewSent);
  }

  /// Draws the button, the chip or the fallback.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final pending = ref.watch(pendingReviewProvider(listingId));
    final deal = pending.value;
    // isReloading: the user changed, so the old answer is wrong.
    if (deal == null || pending.isReloading) return fallback;
    final name =
        ref.watch(sellerNamesProvider)[deal.partnerId] ?? l10n.memberFallback;
    final text = label ?? l10n.rateName(name);

    if (asChip) {
      return ActionChip(
        avatar: const Icon(Icons.star_border),
        label: Text(text),
        onPressed: () => _rate(context, deal, name),
      );
    }
    return AppButton(label: text, onPressed: () => _rate(context, deal, name));
  }
}
