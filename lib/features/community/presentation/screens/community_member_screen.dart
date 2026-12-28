// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chat/presentation/screens/chat_entry.dart';
import '../../data/models/post.dart';
import '../providers/community_repository_providers.dart';
import '../providers/community_session_provider.dart';
import '../providers/follow_providers.dart';
import '../widgets/community_messages.dart';
import '../widgets/follow_button.dart';
import '../widgets/follow_counts.dart';
import '../widgets/member_clubs.dart';
import '../widgets/member_listings.dart';
import '../widgets/person_avatar.dart';
import '../widgets/post_tile.dart';
import '../widgets/report_dialog.dart';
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
    final name = ref.watch(memberNameProvider(userId));
    final isMe = userId == ref.watch(communityCurrentUserProvider);

    return Scaffold(
      appBar: AppBar(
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
      body: PageWidth(
          child: RefreshIndicator(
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
            MemberListings(userId: userId),
            SectionHeader(
              title: AppLocalizations.of(context)!.communityTabPosts,
            ),
            const SizedBox(height: AppSpacing.sm),
            ..._buildPosts(context, ref, name),
          ],
        ),
      )),
    );
  }

  // Avatar, name, the two counts, then Follow and Message.
  Widget _buildHeader(BuildContext context, WidgetRef ref, String name) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isMe = userId == ref.watch(communityCurrentUserProvider);
    return Column(
      children: [
        PersonAvatar(
          userId: userId,
          name: name,
          radius: AppSizes.profileAvatarRadius,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(name, style: theme.textTheme.headlineSmall),
        MemberClubs(userId: userId),
        FollowCounts(userId: userId),
        if (!isMe)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FollowButton(userId: userId),
              OutlinedButton.icon(
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  size: AppSizes.smallIcon,
                ),
                label: Text(l10n.message),
                onPressed: () => openChatWith(
                  context,
                  ref,
                  otherUserId: userId,
                ),
              ),
            ],
          ),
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
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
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
