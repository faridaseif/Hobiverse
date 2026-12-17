// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/community.dart';
import '../../data/models/post.dart';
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
  Future<Community?> build() {
    ref.watch(communityCurrentUserProvider);
    return ref.watch(communityRepositoryProvider).getCommunity(hobbyId);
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
    // The list and the members tab show the change too.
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
    return ref
        .watch(postsRepositoryProvider)
        .getPosts(hobbyIds: [hobbyId], limit: 100);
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
