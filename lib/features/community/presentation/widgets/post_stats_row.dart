// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import 'like_button.dart';

/// The like button and the comment count under a post.
/// A Wrap, so long counts (in Arabic) move to a second line instead of
/// overflowing on small phones.
class PostStatsRow extends StatelessWidget {
  /// Creates the row. [onLike] null shows the like count only.
  const PostStatsRow({super.key, required this.post, required this.onLike});

  final Post post;
  final VoidCallback? onLike;

  /// Draws the heart and the comment count.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        LikeButton(
          liked: post.likedByMe,
          count: post.likeCount,
          onPressed: onLike,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.chat_bubble_outline, size: AppSizes.smallIcon),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.communityCommentCount(post.commentCount),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
