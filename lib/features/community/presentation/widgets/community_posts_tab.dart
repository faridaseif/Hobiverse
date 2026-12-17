// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import '../providers/community_details_provider.dart';
import '../providers/community_repository_providers.dart';
import '../screens/post_details_screen.dart';
import 'community_messages.dart';
import 'post_tile.dart';

/// The Posts tab (discussions and showcases) or the Questions tab.
class CommunityPostsTab extends ConsumerWidget {
  /// Creates the tab. [questions] picks the Questions tab.
  const CommunityPostsTab({
    super.key,
    required this.hobbyId,
    required this.questions,
  });

  final String hobbyId;
  final bool questions;

  // Likes or unlikes a post, and says so if it fails.
  Future<void> _toggleLike(
      BuildContext context, WidgetRef ref, Post post) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref.read(communityPostsProvider(hobbyId).notifier).toggleLike(post);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
    }
  }

  /// Draws the list, or the loading, error or empty state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final posts = ref.watch(communityPostsProvider(hobbyId));

    if (posts.hasError && !posts.isLoading) {
      return ErrorState(
        onRetry: () => ref.invalidate(communityPostsProvider(hobbyId)),
      );
    }
    final all = posts.value;
    if (all == null) return const LoadingState();
    final items =
        all.where((p) => (p.type == PostType.question) == questions).toList();
    if (items.isEmpty) {
      return EmptyState(
        icon: questions ? Icons.help_outline : Icons.forum_outlined,
        message: questions ? l10n.communityNoQuestions : l10n.communityNoPosts,
      );
    }

    final repository = ref.watch(postsRepositoryProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(communityPostsProvider(hobbyId).future),
      child: ListView.builder(
        // Room under the last post for the "New post" button.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSizes.fabClearance,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: PostTile(
            key: ValueKey(items[index].id),
            post: items[index],
            imageUrl: repository.getImageUrl,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PostDetailsScreen(postId: items[index].id),
            )),
            onLike: () => _toggleLike(context, ref, items[index]),
          ),
        ),
      ),
    );
  }
}
