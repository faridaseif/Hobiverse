// Owner: M2. Feature-local until the shared PostCard (M3) is ready.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import '../providers/community_session_provider.dart';
import 'person_avatar.dart';
import 'post_type_badge.dart';

/// A rounded card with the author, time, type, text, photo and counts.
class PostTile extends StatelessWidget {
  /// Creates the card for [post]. [imageUrl] turns a photo path into a URL.
  const PostTile({
    super.key,
    required this.post,
    required this.imageUrl,
    this.onTap,
  });

  final Post post;
  final String Function(String path) imageUrl;
  final VoidCallback? onTap;

  /// Draws the post.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = communityUserName(post.authorId);
    final days = DateTime.now().difference(post.createdAt).inDays;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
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
              const SizedBox(height: AppSpacing.sm),
              if (post.title != null)
                Text(post.title!, style: theme.textTheme.titleMedium),
              Text(
                post.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              if (post.images.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: SizedBox(
                    height: AppSizes.bannerHeight,
                    width: double.infinity,
                    child: HobbyImage(
                      path: imageUrl(post.images.first.path),
                      hobbySlug: '',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    post.likedByMe ? Icons.favorite : Icons.favorite_border,
                    size: AppSizes.smallIcon,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(l10n.communityLikeCount(post.likeCount),
                      style: theme.textTheme.bodySmall),
                  const SizedBox(width: AppSpacing.md),
                  const Icon(Icons.chat_bubble_outline,
                      size: AppSizes.smallIcon),
                  const SizedBox(width: AppSpacing.xs),
                  Text(l10n.communityCommentCount(post.commentCount),
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
