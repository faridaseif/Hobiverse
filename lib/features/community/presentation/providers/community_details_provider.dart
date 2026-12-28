// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../../data/models/community.dart';
import '../../data/models/post.dart';
import 'community_changes_provider.dart';
import 'communities_provider.dart';
import 'community_repository_providers.dart';
import 'community_session_provider.dart';

/// One community with its counts (null if the hobby does not exist).
final communityDetailsProvider = AsyncNotifierProvider.autoDispose
    .family<CommunityDetailsNotifier, Community?, String>(
  CommunityDetailsNotifier.new,
  retry: (count, error) => null,
);

/// Loads one community and joins or leaves it.
class CommunityDetailsNotifier extends AsyncNotifier<Community?> {
  /// Remembers which community (hobby id) to load.
  CommunityDetailsNotifier(this.hobbyId);

  final String hobbyId;

  /// Loads the community again when the signed-in user changes.
  @override
  Future<Community?> build() async {
    ref.watch(communityCurrentUserProvider);
    final repository = ref.watch(communityRepositoryProvider);
    final hobbies = ref.watch(myHobbiesProvider.future);
    try {
      await hobbies;
    } catch (_) {
      // The repository below reports the problem.
    }
    return repository.getCommunity(hobbyId);
  }

  /// Joins the community, or leaves it if already joined.
  /// Errors are rethrown so the screen can show a SnackBar.
  Future<void> toggleJoin() async {
    final repository = ref.read(communityRepositoryProvider);
    final community = state.value;
    if (community == null) return;
    if (community.isJoined) {
      await repository.leaveCommunity(hobbyId);
    } else {
      await repository.joinCommunity(hobbyId);
    }
    // The list, the members tab and the feed show the change too.
    ref.invalidate(myHobbiesProvider);
    ref.invalidate(communitiesProvider);
    ref.invalidate(communityMembersProvider(hobbyId));
    ref.invalidateSelf();
    await future;
  }
}

/// A community's posts of every type, newest first.
/// The Posts and Questions tabs each pick their own types from this list.
final communityPostsProvider = AsyncNotifierProvider.autoDispose
    .family<CommunityPostsNotifier, List<Post>, String>(
  CommunityPostsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the posts of one community.
class CommunityPostsNotifier extends AsyncNotifier<List<Post>> {
  /// Remembers which community (hobby id) to load.
  CommunityPostsNotifier(this.hobbyId);

  final String hobbyId;

  /// Loads the posts (the "liked by me" marks depend on the user).
  @override
  Future<List<Post>> build() {
    ref.watch(communityCurrentUserProvider);
    ref.watch(communityChangesProvider);
    return ref
        .watch(postsRepositoryProvider)
        .getPosts(hobbyIds: [hobbyId], limit: 100);
  }

  /// Likes a post in the list, or removes the like. Errors are rethrown.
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

  /// Publishes a post in this community. Errors are rethrown.
  Future<void> createPost({
    required PostType type,
    String? title,
    required String body,
    List<String> imagePaths = const [],
  }) async {
    await ref.read(postsRepositoryProvider).createPost(
          hobbyId: hobbyId,
          type: type,
          title: title,
          body: body,
          imagePaths: imagePaths,
        );
    ref.read(communityChangesProvider.notifier).changed();
    // The post count on the header and the list changes too.
    ref.invalidate(communityDetailsProvider(hobbyId));
    ref.invalidate(communitiesProvider);
    ref.invalidateSelf();
    await future;
  }
}

/// The user ids of a community's members.
final communityMembersProvider = AsyncNotifierProvider.autoDispose
    .family<CommunityMembersNotifier, List<String>, String>(
  CommunityMembersNotifier.new,
  retry: (count, error) => null,
);

/// Loads the members of one community.
class CommunityMembersNotifier extends AsyncNotifier<List<String>> {
  /// Remembers which community (hobby id) to load.
  CommunityMembersNotifier(this.hobbyId);

  final String hobbyId;

  /// Loads the member ids.
  @override
  Future<List<String>> build() {
    return ref.watch(communityRepositoryProvider).getMemberIds(hobbyId);
  }
}
