// Owner: M2. Feature-local until the shared PostCard (M3) is ready.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../data/models/post.dart';
import 'author_header.dart';
import 'post_stats_row.dart';
import 'post_photo.dart';
import 'post_type_badge.dart';

/// A rounded card with the author, time, type, text, photo and counts.
class PostTile extends StatelessWidget {
  /// Creates the card for [post]. [imageUrl] turns a photo path into a URL.
  const PostTile({
    super.key,
    required this.post,
    required this.imageUrl,
    this.onTap,
    this.onLike,
  });

  final Post post;
  final String Function(String path) imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onLike; // null shows the like count only

  /// Draws the post.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
              AuthorHeader(
                authorId: post.authorId,
                createdAt: post.createdAt,
                trailing: PostTypeBadge(type: post.type),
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
                    child: PostPhoto(source: imageUrl(post.images.first.path)),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              PostStatsRow(post: post, onLike: onLike),
            ],
          ),
        ),
      ),
    );
  }
}
