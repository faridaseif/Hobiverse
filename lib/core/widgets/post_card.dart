import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../constants/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/hobby_look.dart';
import 'hobby_image.dart';
import 'hobby_patch.dart';
import 'like_pill.dart';
import 'pattern_box.dart';
import 'stitches.dart';
import 'user_avatar.dart';

/// A community post. A question is a block in its club's color, a post with a
/// photo leads with the photo, and anything else is a stitched note.
class PostCard extends StatelessWidget {
  /// Creates the card. [subtitle] is usually the hobby and how long ago.
  const PostCard({
    super.key,
    required this.authorName,
    required this.subtitle,
    required this.body,
    required this.likeCount,
    required this.commentCount,
    this.type = PostType.discussion,
    this.title,
    this.authorAvatarUrl,
    this.imagePath,
    this.hobbySlug = '',
    this.isLiked = false,
    this.onTap,
    this.onLikeTap,
  });

  final PostType type;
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

  /// Picks the shape for this kind of post.
  @override
  Widget build(BuildContext context) {
    final look = hobbyLook(hobbySlug);
    final paperInk = Theme.of(context).colorScheme.onSurface;
    Widget content;
    if (imagePath != null) {
      content = _buildShowcase(context, look, paperInk);
    } else if (type == PostType.question) {
      content = PatternBox(
        look: look,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _buildText(context, look.ink, big: true),
        ),
      );
    } else {
      content = _buildNote(context, look, paperInk);
    }
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Stack(
        children: [
          content,
          // On top, so the ripple also shows over photos and patterns.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                button: true,
                label: title ?? body,
                child: InkWell(onTap: onTap),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: _isBlock ? AppSpacing.lg : AppSpacing.md,
            start: _start,
            child: LikePill(
              isLiked: isLiked,
              count: likeCount,
              ink: _isBlock ? look.ink : paperInk,
              likedColor: _isBlock ? null : AppColors.terracotta,
              onTap: onLikeTap,
            ),
          ),
        ],
      ),
    );
  }

  // A question without a photo is a color block.
  bool get _isBlock => type == PostType.question && imagePath == null;

  // Where the text starts, so the like pill lines up with it.
  double get _start {
    if (_isBlock) return AppSpacing.lg;
    if (imagePath != null) return AppSpacing.md;
    return AppSizes.spine + AppSpacing.md;
  }

  // The photo, then the text, with the club's patch sewn over the seam.
  Widget _buildShowcase(BuildContext context, HobbyLook look, Color ink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AspectRatio(
              aspectRatio: AppSizes.showcaseRatio,
              child: HobbyImage(path: imagePath, hobbySlug: hobbySlug),
            ),
            PositionedDirectional(
              bottom: -AppSizes.patchSmall / 2,
              end: AppSpacing.md,
              child: HobbyPatch(look: look, size: AppSizes.patchSmall),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _buildText(context, ink),
        ),
      ],
    );
  }

  // Paper with a stitched edge in the club's color.
  Widget _buildNote(BuildContext context, HobbyLook look, Color ink) {
    return Stack(
      children: [
        PositionedDirectional(
          top: 0,
          bottom: 0,
          start: 0,
          width: AppSizes.spine,
          child: ColoredBox(
            color: look.color,
            child:
                Center(child: Stitches(color: look.ink, axis: Axis.vertical)),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSizes.spine + AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: _buildText(context, ink),
        ),
      ],
    );
  }

  // Author, title, text and the comment count, all in [ink].
  Widget _buildText(BuildContext context, Color ink, {bool big = false}) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final soft = ink.withValues(alpha: 0.8);
    final titleStyle = big ? text.headlineSmall! : text.titleLarge!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            UserAvatar(
              name: authorName,
              imageUrl: authorAvatarUrl,
              radius: AppSizes.smallIcon,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(authorName,
                      style: text.titleSmall!.copyWith(color: ink)),
                  Text(subtitle, style: text.labelSmall!.copyWith(color: soft)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (title != null) ...[
          Text(title!, style: titleStyle.copyWith(color: ink)),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(
          body,
          maxLines: big ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: text.bodyMedium!.copyWith(color: soft),
        ),
        const SizedBox(height: AppSpacing.md),
        // The like pill sits at the start of this line, on top of the ripple.
        SizedBox(
          height: AppSizes.likePillHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const SizedBox(width: AppSizes.patchTile), // the like pill
              if (type != PostType.question) ...[
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: AppSizes.smallIcon,
                  color: ink,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  type == PostType.question
                      ? l10n.feedAnswers(commentCount)
                      : '$commentCount',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(color: ink),
                ),
              ),
              if (type == PostType.question)
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppSizes.smallIcon,
                  color: _isBlock ? ink : AppColors.terracotta,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
