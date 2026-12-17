// Owner: M2.
import '../models/community_exception.dart';
import '../models/follow.dart';
import 'follows_repository.dart';
import 'mock_community_store.dart';

/// Keeps follows in memory and follows the same rules as the database.
class MockFollowsRepository implements FollowsRepository {
  /// [currentUser] says who is signed in ('' means nobody).
  MockFollowsRepository(this._store, this._currentUser);

  final MockCommunityStore _store;
  final String Function() _currentUser;

  @override
  Future<void> follow(String userId) async {
    final me = _currentUser();
    if (me.isEmpty) throw CommunityException(CommunityError.notSignedIn);
    if (me == userId) throw CommunityException(CommunityError.selfFollow);
    if (await isFollowing(userId)) return;
    _store.follows.add(
      Follow(followerId: me, followeeId: userId, createdAt: DateTime.now()),
    );
  }

  @override
  Future<void> unfollow(String userId) async {
    final me = _currentUser();
    _store.follows
        .removeWhere((f) => f.followerId == me && f.followeeId == userId);
  }

  @override
  Future<bool> isFollowing(String userId) async {
    final me = _currentUser();
    return _store.follows
        .any((f) => f.followerId == me && f.followeeId == userId);
  }

  @override
  Future<List<String>> getFollowerIds(String userId) async {
    final rows = _store.follows.where((f) => f.followeeId == userId).toList();
    rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return [for (final f in rows) f.followerId];
  }

  @override
  Future<List<String>> getFollowingIds(String userId) async {
    final rows = _store.follows.where((f) => f.followerId == userId).toList();
    rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return [for (final f in rows) f.followeeId];
  }
}
