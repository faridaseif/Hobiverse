import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'hobby_image.dart';
import 'user_avatar.dart';

/// A community post: author, hobby, text, optional photo, likes and comments.
class PostCard extends StatelessWidget {
  /// Creates the card. [subtitle] is usually the hobby and how long ago.
  const PostCard({
    super.key,
    required this.authorName,
    required this.subtitle,
    required this.body,
    required this.likeCount,
    required this.commentCount,
    this.title,
    this.authorAvatarUrl,
    this.imagePath,
    this.hobbySlug = '',
    this.isLiked = false,
    this.onTap,
    this.onLikeTap,
  });

  final String authorName;
  final String? authorAvatarUrl;
  final String subtitle;
  final String? title; // questions and showcases have a title
  final String body;
  final String? imagePath;
  final String hobbySlug;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final VoidCallback? onTap;
  final VoidCallback? onLikeTap;

  /// Draws the white rounded card.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
    );

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(name: authorName, imageUrl: authorAvatarUrl),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(authorName, style: theme.textTheme.titleSmall),
                        Text(subtitle, style: muted),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (title != null)
                Text(title!, style: theme.textTheme.titleMedium),
              Text(
                body,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              if (imagePath != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: HobbyImage(path: imagePath, hobbySlug: hobbySlug),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  IconButton(
                    onPressed: onLikeTap,
                    icon: Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? AppColors.terracotta : null,
                      size: AppSizes.smallIcon,
                    ),
                  ),
                  Text('$likeCount', style: muted),
                  const SizedBox(width: AppSpacing.md),
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: AppSizes.smallIcon,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text('$commentCount', style: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
