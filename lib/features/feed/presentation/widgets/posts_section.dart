// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ai/data/models/translated_text.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/appear.dart';
import '../../../../core/widgets/post_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/screens/post_details_screen.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/models/feed_item.dart';
import '../providers/feed_providers.dart';
import 'section_state.dart';

/// "From the community": the newest posts about your hobbies. The feed shows
/// them in two parts, so items to buy and sell come in between.
class PostsSection extends ConsumerWidget {
  /// The first [count] posts under a header.
  const PostsSection.first(this.count, {super.key}) : isFirst = true;

  /// Everything after the first [count] posts, without a header.
  const PostsSection.rest(this.count, {super.key}) : isFirst = false;

  final int count;
  final bool isFirst;

  // Likes or unlikes a post, and says so if it fails.
  Future<void> _like(BuildContext context, WidgetRef ref, FeedItem post) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.somethingWentWrong;
    try {
      await ref.read(feedPostsProvider.notifier).toggleLike(post);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // One post, with its author and hobby looked up.
  Widget _card(BuildContext context, WidgetRef ref, FeedItem post) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final hobby = hobbyOf(ref, post.hobbyId);
    final days = DateTime.now().difference(post.createdAt).inDays;
    final shown = ShownText.of(
      context,
      ref,
      type: TranslatedContent.post,
      id: post.id,
      title: post.title,
      body: post.body,
    );
    return PostCard(
      key: ValueKey(post.id),
      type: post.postType ?? PostType.discussion,
      authorName: ref.watch(userNameProvider(post.authorId)),
      authorAvatarUrl: ref.watch(userPhotoProvider(post.authorId)),
      isLiked: post.isMine,
      onTap: () => openAboveTabs(context, PostDetailsScreen(postId: post.id)),
      onLikeTap: () => _like(context, ref, post),
      subtitle: '${hobby?.name(isArabic) ?? ''}'
          ' · ${l10n.postedAgo(days < 0 ? 0 : days)}',
      title: post.title.isEmpty ? null : shown.title,
      body: shown.body,
      buildBelowText: (ink) => TranslateButton(shown: shown, color: ink),
      imagePath: post.imagePath,
      hobbySlug: hobby?.slug ?? '',
      likeCount: post.likeCount,
      commentCount: post.commentCount,
    );
  }

  /// Draws this part's posts.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final posts = ref.watch(feedPostsProvider);
    final state = sectionState(posts, l10n, l10n.feedNoPosts);
    final all = posts.value ?? <FeedItem>[];
    final mine = isFirst ? all.take(count).toList() : all.skip(count).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isFirst) ...[
          SectionHeader(title: l10n.feedFromCommunity),
          const SizedBox(height: AppSpacing.md),
          if (state != null) state,
        ],
        for (var i = 0; i < mine.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.md),
            child: Appear(order: i, child: _card(context, ref, mine[i])),
          ),
      ],
    );
  }
}
