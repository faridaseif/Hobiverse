import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../constants/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/hobby_look.dart';
import '../utils/text_direction.dart';
import 'hobby_image.dart';
import 'hobby_patch.dart';
import 'like_pill.dart';
import 'pattern_box.dart';
import 'stitches.dart';
import 'tap_scale.dart';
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
    this.onAuthorTap,
    this.morePhotos = const [],
    this.expanded = false,
    this.buildBelowText,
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
  final VoidCallback? onAuthorTap;
  final List<String> morePhotos; // shown under the text when [expanded]
  final bool expanded; // the whole post, for its details page
  final Widget Function(Color ink)? buildBelowText; // the translate button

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
    final card = Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: content,
    );
    if (onTap == null) return card;
    return TapScale(onTap: onTap, child: card);
  }

  // A question without a photo is a color block.
  bool get _isBlock => type == PostType.question && imagePath == null;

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
    final text = Theme.of(context).textTheme;
    final soft = ink.withValues(alpha: 0.8);
    final titleStyle = big ? text.headlineSmall! : text.titleLarge!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onAuthorTap,
          child: Row(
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
                    Text(subtitle,
                        style: text.labelSmall!.copyWith(color: soft)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (title != null) ...[
          Text(
            title!,
            textDirection: directionOf(title!),
            style: titleStyle.copyWith(color: ink),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(
          body,
          textDirection: directionOf(body),
          maxLines: expanded ? null : (big ? 2 : 3),
          overflow: expanded ? null : TextOverflow.ellipsis,
          style: (expanded ? text.bodyLarge! : text.bodyMedium!)
              .copyWith(color: soft),
        ),
        if (buildBelowText != null) buildBelowText!(ink),
        for (final photo in morePhotos)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: AspectRatio(
                aspectRatio: AppSizes.showcaseRatio,
                child: HobbyImage(path: photo, hobbySlug: hobbySlug),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        // A Wrap, so long counts move to a second line on small phones.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              LikePill(
                isLiked: isLiked,
                count: likeCount,
                ink: ink,
                likedColor: _isBlock ? null : AppColors.terracotta,
                onTap: onLikeTap,
              ),
              _buildCount(context, ink),
            ],
          ),
        ),
      ],
    );
  }

  // "2 answers" on a question, otherwise a bubble and the number.
  Widget _buildCount(BuildContext context, Color ink) {
    final l10n = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.labelLarge!.copyWith(color: ink);
    final isQuestion = type == PostType.question;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isQuestion) ...[
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: AppSizes.smallIcon,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            isQuestion
                ? l10n.feedAnswers(commentCount)
                : l10n.communityCommentCount(commentCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (isQuestion && !expanded)
          Icon(
            Icons.chevron_right_rounded,
            size: AppSizes.smallIcon,
            color: ink,
          ),
      ],
    );
  }
}
