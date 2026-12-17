// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import '../providers/community_session_provider.dart';
import 'like_button.dart';
import 'person_avatar.dart';
import 'post_photo.dart';
import 'post_type_badge.dart';

/// The whole post on its details page: author, text, every photo, likes.
class PostContent extends StatelessWidget {
  /// Creates the content. [imageUrl] turns a photo path into a URL.
  const PostContent({
    super.key,
    required this.post,
    required this.imageUrl,
    required this.onLike,
  });

  final Post post;
  final String Function(String path) imageUrl;
  final VoidCallback onLike;

  /// Draws the post from top to bottom.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = communityUserName(post.authorId);
    final days = DateTime.now().difference(post.createdAt).inDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PersonAvatar(name: name),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleSmall),
                  Text(
                    l10n.postedAgo(days < 0 ? 0 : days),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            PostTypeBadge(type: post.type),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (post.title != null)
          Text(post.title!, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(post.body, style: theme.textTheme.bodyLarge),
        for (final image in post.images) ...[
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: AppSizes.bannerHeight,
              width: double.infinity,
              child: PostPhoto(source: imageUrl(image.path)),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            LikeButton(
              liked: post.likedByMe,
              count: post.likeCount,
              onPressed: onLike,
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.chat_bubble_outline, size: AppSizes.smallIcon),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.communityCommentCount(post.commentCount),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
