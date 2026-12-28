// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/post.dart';
import 'community_changes_provider.dart';
import 'community_repository_providers.dart';
import 'community_session_provider.dart';

/// Who follows a person, who they follow, and whether you follow them.
/// Built from the follows table; not a table itself.
class FollowStats {
  /// Creates the stats.
  FollowStats({
    required this.followerIds,
    required this.followingIds,
    required this.isFollowedByMe,
  });

  final List<String> followerIds; // newest first
  final List<String> followingIds; // newest first
  final bool isFollowedByMe;
}

/// The follow stats of one person.
final followStatsProvider = AsyncNotifierProvider.autoDispose
    .family<FollowStatsNotifier, FollowStats, String>(
  FollowStatsNotifier.new,
  retry: (count, error) => null,
);

/// Loads a person's follow stats and follows or unfollows them.
class FollowStatsNotifier extends AsyncNotifier<FollowStats> {
  /// Remembers whose stats to load.
  FollowStatsNotifier(this.userId);

  final String userId;

  /// Loads the lists again when the signed-in user changes.
  @override
  Future<FollowStats> build() async {
    ref.watch(communityCurrentUserProvider);
    final repository = ref.watch(followsRepositoryProvider);
    final followers = await repository.getFollowerIds(userId);
    final following = await repository.getFollowingIds(userId);
    final followed = await repository.isFollowing(userId);
    return FollowStats(
      followerIds: followers,
      followingIds: following,
      isFollowedByMe: followed,
    );
  }

  /// Follows this person, or unfollows them. Errors are rethrown.
  Future<void> toggleFollow() async {
    final repository = ref.read(followsRepositoryProvider);
    final followed = await repository.isFollowing(userId);
    if (followed) {
      await repository.unfollow(userId);
    } else {
      await repository.follow(userId);
    }
    // Your own "following" count changes too.
    ref.invalidate(followStatsProvider(ref.read(communityCurrentUserProvider)));
    ref.invalidateSelf();
    await future;
  }
}

/// The posts one person wrote, newest first.
final memberPostsProvider = AsyncNotifierProvider.autoDispose
    .family<MemberPostsNotifier, List<Post>, String>(
  MemberPostsNotifier.new,
  retry: (count, error) => null,
);

/// Loads one person's posts and likes them.
class MemberPostsNotifier extends AsyncNotifier<List<Post>> {
  /// Remembers whose posts to load.
  MemberPostsNotifier(this.userId);

  final String userId;

  /// Loads the posts (the like marks depend on the signed-in user).
  @override
  Future<List<Post>> build() {
    ref.watch(communityCurrentUserProvider);
    ref.watch(communityChangesProvider);
    return ref
        .watch(postsRepositoryProvider)
        .getPosts(authorId: userId, limit: 100);
  }

  /// Likes a post, or removes the like. Errors are rethrown.
  Future<void> toggleLike(Post post) async {
    final repository = ref.read(postsRepositoryProvider);
    if (post.likedByMe) {
      await repository.unlikePost(post.id);
    } else {
      await repository.likePost(post.id);
    }
    ref.read(communityChangesProvider.notifier).changed();
    ref.invalidateSelf();
    await future;
  }
}
