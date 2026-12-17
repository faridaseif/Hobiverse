// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import '../providers/community_repository_providers.dart';
import '../providers/community_session_provider.dart';
import '../providers/follow_providers.dart';
import '../widgets/community_messages.dart';
import '../widgets/follow_button.dart';
import '../widgets/person_avatar.dart';
import '../widgets/post_tile.dart';
import '../widgets/report_dialog.dart';
import 'follow_list_screen.dart';
import 'post_details_screen.dart';

/// Opens a person's community page.
void openMemberPage(BuildContext context, String userId) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => CommunityMemberScreen(userId: userId),
  ));
}

/// A hobbyist's page in the communities: follow counts, Follow, and posts.
/// M4's profile screen can show the same counts with FollowsRepository.
class CommunityMemberScreen extends ConsumerWidget {
  /// Creates the page for the person with [userId].
  const CommunityMemberScreen({super.key, required this.userId});

  final String userId;

  // Opens the Followers or Following list.
  void _openList(BuildContext context, bool following) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          FollowListScreen(userId: userId, showFollowing: following),
    ));
  }

  // Likes a post, and says so if it fails.
  Future<void> _like(BuildContext context, WidgetRef ref, Post post) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref.read(memberPostsProvider(userId).notifier).toggleLike(post);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
    }
  }

  /// Draws the header and the posts.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final name = communityUserName(userId);
    final isMe = userId == ref.watch(communityCurrentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          // You can report other members, not yourself.
          if (!isMe)
            PopupMenuButton<String>(
              tooltip: l10n.communityMoreActions,
              onSelected: (_) => showReportDialog(
                context,
                targetType: ReportTarget.profile,
                targetId: userId,
                title: l10n.communityReportMember,
              ),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'report',
                  child: Text(l10n.communityReport),
                ),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(followStatsProvider(userId));
          ref.invalidate(memberPostsProvider(userId));
          await ref.read(memberPostsProvider(userId).future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _buildHeader(context, ref, name),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(
              title: AppLocalizations.of(context)!.communityTabPosts,
            ),
            const SizedBox(height: AppSpacing.sm),
            ..._buildPosts(context, ref, name),
          ],
        ),
      ),
    );
  }

  // Avatar, name, the two counts and the Follow button.
  Widget _buildHeader(BuildContext context, WidgetRef ref, String name) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final stats = ref.watch(followStatsProvider(userId));

    Widget counts;
    if (stats.hasError && !stats.isLoading) {
      counts = TextButton(
        onPressed: () => ref.invalidate(followStatsProvider(userId)),
        child: Text(l10n.tryAgain),
      );
    } else if (!stats.hasValue) {
      counts = const LoadingState();
    } else {
      counts = Wrap(
        alignment: WrapAlignment.center,
        children: [
          TextButton(
            onPressed: () => _openList(context, false),
            child: Text(
              l10n.communityFollowerCount(stats.value!.followerIds.length),
            ),
          ),
          TextButton(
            onPressed: () => _openList(context, true),
            child: Text(
              l10n.communityFollowingCount(stats.value!.followingIds.length),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        PersonAvatar(name: name, radius: AppSizes.roundButton),
        const SizedBox(height: AppSpacing.sm),
        Text(name, style: theme.textTheme.titleLarge),
        counts,
        FollowButton(userId: userId),
      ],
    );
  }

  // The posts, or the loading, error or empty state.
  List<Widget> _buildPosts(BuildContext context, WidgetRef ref, String name) {
    final l10n = AppLocalizations.of(context)!;
    final posts = ref.watch(memberPostsProvider(userId));
    if (posts.hasError && !posts.isLoading) {
      return [
        ErrorState(onRetry: () => ref.invalidate(memberPostsProvider(userId))),
      ];
    }
    final items = posts.value;
    if (items == null) return const [LoadingState()];
    if (items.isEmpty) {
      return [
        EmptyState(
          icon: Icons.forum_outlined,
          message: l10n.communityNoMemberPosts(name),
        ),
      ];
    }
    final repository = ref.watch(postsRepositoryProvider);
    return [
      for (final post in items)
        Padding(
          key: ValueKey(post.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: PostTile(
            post: post,
            imageUrl: repository.getImageUrl,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PostDetailsScreen(postId: post.id),
            )),
            onLike: () => _like(context, ref, post),
          ),
        ),
    ];
  }
}
