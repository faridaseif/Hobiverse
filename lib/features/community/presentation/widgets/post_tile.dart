// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ai/data/models/translated_text.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/widgets/post_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/models/post.dart';
import '../providers/community_session_provider.dart';
import '../screens/community_member_screen.dart';

/// Fills the shared PostCard with a post. [expanded] shows the whole text and
/// every photo, for the details page.
class PostTile extends ConsumerWidget {
  /// Creates the card for [post]. [imageUrl] turns a photo path into a URL.
  const PostTile({
    super.key,
    required this.post,
    required this.imageUrl,
    this.onTap,
    this.onLike,
    this.expanded = false,
  });

  final Post post;
  final String Function(String path) imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final bool expanded;

  // "Question", "Showcase" or "Discussion".
  String _typeName(AppLocalizations l10n) {
    if (post.type == PostType.question) return l10n.communityTypeQuestion;
    if (post.type == PostType.showcase) return l10n.communityTypeShowcase;
    return l10n.communityTypeDiscussion;
  }

  /// Looks up the author and the hobby, then draws the card.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final days = DateTime.now().difference(post.createdAt).inDays;
    var slug = '';
    for (final hobby in ref.watch(communityHobbiesProvider).value ?? []) {
      if (hobby.id == post.hobbyId) slug = hobby.slug;
    }

    final shown = ShownText.of(
      context,
      ref,
      type: TranslatedContent.post,
      id: post.id,
      title: post.title ?? '',
      body: post.body,
    );

    return PostCard(
      type: post.type,
      authorName: ref.watch(memberNameProvider(post.authorId)),
      authorAvatarUrl: ref.watch(userPhotoProvider(post.authorId)),
      subtitle: '${_typeName(l10n)} · ${l10n.postedAgo(days < 0 ? 0 : days)}',
      title: post.title == null ? null : shown.title,
      body: shown.body,
      buildBelowText: (ink) => TranslateButton(shown: shown, color: ink),
      imagePath: post.images.isEmpty ? null : imageUrl(post.images.first.path),
      morePhotos: [
        if (expanded)
          for (final image in post.images.skip(1)) imageUrl(image.path),
      ],
      hobbySlug: slug,
      isLiked: post.likedByMe,
      likeCount: post.likeCount,
      commentCount: post.commentCount,
      expanded: expanded,
      onTap: onTap,
      onLikeTap: onLike,
      onAuthorTap: () => openMemberPage(context, post.authorId),
    );
  }
}
