// CONTRACT for follows. Owner: M2.
// Other members use ONLY this interface, never the tables directly.

/// Following other hobbyists.
abstract class FollowsRepository {
  /// The signed-in user follows [userId]. Following twice does nothing.
  Future<void> follow(String userId);

  /// The signed-in user stops following [userId].
  Future<void> unfollow(String userId);

  /// True if the signed-in user follows [userId].
  Future<bool> isFollowing(String userId);

  /// Who follows [userId], newest first.
  Future<List<String>> getFollowerIds(String userId);

  /// Who [userId] follows, newest first.
  Future<List<String>> getFollowingIds(String userId);
}
