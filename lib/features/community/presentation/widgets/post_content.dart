// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../data/models/post.dart';
import 'author_header.dart';
import 'post_stats_row.dart';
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
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthorHeader(
          authorId: post.authorId,
          createdAt: post.createdAt,
          trailing: PostTypeBadge(type: post.type),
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
        PostStatsRow(post: post, onLike: onLike),
      ],
    );
  }
}
