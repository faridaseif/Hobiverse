// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../profile/presentation/providers/profile_providers.dart';
import '../../../data/models/review.dart';
import '../../providers/current_user_provider.dart';
import '../../providers/listing_details_provider.dart';
import '../../providers/seller_names_provider.dart';
import '../deals/person_avatar.dart';
import 'rating_stars.dart';

/// Opens the list of a seller's reviews from the bottom.
void showReviewsSheet(BuildContext context, String sellerId, String name) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => ReviewsSheet(sellerId: sellerId, sellerName: name),
  );
}

/// The reviews written about one seller.
class ReviewsSheet extends ConsumerWidget {
  /// Creates the sheet.
  const ReviewsSheet({
    super.key,
    required this.sellerId,
    required this.sellerName,
  });

  final String sellerId;
  final String sellerName;

  /// Draws the title and the reviews.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isMe = sellerId == ref.watch(currentUserIdProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          SectionHeader(
            title: isMe ? l10n.yourReviews : l10n.reviewsOf(sellerName),
          ),
          Expanded(child: _buildList(context, ref)),
        ],
      ),
    );
  }

  // Loading, error, empty or the list.
  Widget _buildList(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(sellerReviewsProvider(sellerId));
    if (reviews.isLoading && !reviews.hasValue) return const LoadingState();
    if (reviews.hasError) {
      return ErrorState(
        onRetry: () => ref.invalidate(sellerReviewsProvider(sellerId)),
      );
    }
    final items = reviews.value ?? [];
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.star_border,
        message: AppLocalizations.of(context)!.noReviews,
      );
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => _buildReview(context, ref, items[index]),
    );
  }

  // One review: who, stars, comment and date.
  Widget _buildReview(BuildContext context, WidgetRef ref, Review review) {
    final l10n = AppLocalizations.of(context)!;
    final comment = review.comment ?? '';
    var reviewer =
        ref.watch(sellerNameProvider(review.reviewerId)) ?? l10n.memberFallback;
    // The avatar keeps the initial of the name, even when it says "You".
    final avatar = PersonAvatar(
      name: reviewer,
      avatarUrl: ref.watch(userPhotoProvider(review.reviewerId)),
    );
    if (review.reviewerId == ref.watch(currentUserIdProvider)) {
      reviewer = l10n.you;
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: avatar,
      title: Text(reviewer),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RatingStars(rating: review.rating.toDouble()),
          if (comment.isNotEmpty) Text(comment),
        ],
      ),
      trailing: Text(
        intl.DateFormat.yMMMd(l10n.localeName).format(review.createdAt),
      ),
    );
  }
}
