// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../community/presentation/screens/community_member_screen.dart';
import '../../../../community/presentation/widgets/follow_button.dart';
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
        ref.watch(sellerNameProvider(sellerId)) ?? l10n.sellerFallback;
    // Your own card says "You", but the avatar keeps your initial.
    final isMe = sellerId == ref.watch(currentUserIdProvider);
    final name = isMe ? l10n.you : realName;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // The photo opens the seller's page: posts, listings and followers.
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => openMemberPage(context, sellerId),
                  child: CircleAvatar(
                    radius: DetailsSizes.sellerRadius,
                    backgroundColor: AppColors.sand,
                    foregroundColor: AppColors.darkBrown,
                    child:
                        Text(realName.isEmpty ? '' : realName.substring(0, 1)),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => openMemberPage(context, sellerId),
                        child: Text(
                          name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      _buildRating(context, ref, name),
                    ],
                  ),
                ),
              ],
            ),
            // On its own row, so it fits small phones and long names.
            if (showFollow) ...[
              const SizedBox(height: AppSpacing.sm),
              FollowButton(userId: sellerId),
            ],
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
}
