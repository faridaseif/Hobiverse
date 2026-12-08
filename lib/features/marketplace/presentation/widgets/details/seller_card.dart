// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/current_user_provider.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/seller_names_provider.dart';
import 'details_helpers.dart';
import 'rating_stars.dart';
import 'reviews_sheet.dart';

/// Who is selling: avatar, name, rating and a Follow button.
class SellerCard extends ConsumerWidget {
  /// Creates the card. Hide Follow on your own listing.
  const SellerCard({
    super.key,
    required this.sellerId,
    required this.showFollow,
  });

  final String sellerId;
  final bool showFollow;

  /// Draws the white card.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final realName =
        ref.watch(sellerNamesProvider)[sellerId] ?? l10n.sellerFallback;
    // Your own card says "You", but the avatar keeps your initial.
    final isMe = sellerId == ref.watch(currentUserIdProvider);
    final name = isMe ? l10n.you : realName;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: DetailsSizes.sellerRadius,
              backgroundColor: AppColors.sand,
              foregroundColor: AppColors.darkBrown,
              child: Text(realName.isEmpty ? '' : realName.substring(0, 1)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleSmall),
                  _buildRating(context, ref, name),
                ],
              ),
            ),
            if (showFollow) _buildFollow(context),
          ],
        ),
      ),
    );
  }

  // The average rating. Tapping it lists the reviews.
  Widget _buildRating(BuildContext context, WidgetRef ref, String name) {
    final l10n = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.bodySmall;
    final reviews = ref.watch(sellerReviewsProvider(sellerId));

    if (reviews.isLoading && !reviews.hasValue) {
      return const LinearProgressIndicator();
    }
    if (reviews.hasError) {
      return InkWell(
        onTap: () => ref.invalidate(sellerReviewsProvider(sellerId)),
        child:
            Text('${l10n.somethingWentWrong} ${l10n.tryAgain}', style: style),
      );
    }

    final items = reviews.value ?? [];
    var total = 0;
    for (final review in items) {
      total += review.rating;
    }
    final average = items.isEmpty ? 0.0 : total / items.length;
    final number = intl.NumberFormat('0.0', l10n.localeName);

    return InkWell(
      onTap: () => showReviewsSheet(context, sellerId, name),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          RatingStars(rating: average),
          Text(
            items.isEmpty
                ? l10n.noReviews
                : l10n.ratingSummary(items.length, number.format(average)),
            style: style,
          ),
        ],
      ),
    );
  }

  // Following belongs to M2, whose repository has no methods yet.
  Widget _buildFollow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return OutlinedButton(
      style: outlinedPillStyle(),
      // TODO(M1): use M2's FollowsRepository when it is ready.
      onPressed: () =>
          showMessage(ScaffoldMessenger.of(context), l10n.followSoon),
      child: Text(l10n.follow),
    );
  }
}
