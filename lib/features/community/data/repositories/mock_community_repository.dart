// Owner: M2.
// DEV ONLY: the hobby list comes from M1's mock data until M3's
// HobbiesRepository is ready.
import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import '../models/community.dart';
import '../models/community_exception.dart';
import 'community_repository.dart';
import 'mock_community_store.dart';

/// Keeps communities and memberships in memory.
class MockCommunityRepository implements CommunityRepository {
  /// [currentUser] says who is signed in ('' means nobody).
  MockCommunityRepository(this._store, this._currentUser);

  final MockCommunityStore _store;
  final String Function() _currentUser;

  // Builds a community with its counts for the signed-in user.
  Community _build(String hobbyId, String slug, String nameEn, String nameAr) {
    final members = _store.members[hobbyId] ?? [];
    return Community(
      hobbyId: hobbyId,
      slug: slug,
      nameEn: nameEn,
      nameAr: nameAr,
      memberCount: members.length,
      postCount: _store.posts.where((p) => p.hobbyId == hobbyId).length,
      isJoined: members.contains(_currentUser()),
    );
  }

  @override
  Future<List<Community>> getCommunities({String? searchText}) async {
    final search = (searchText ?? '').trim().toLowerCase();
    final result = <Community>[];
    for (final hobby in mockHobbies()) {
      final text = '${hobby.nameEn} ${hobby.nameAr}'.toLowerCase();
      if (!text.contains(search)) continue;
      result.add(_build(hobby.id, hobby.slug, hobby.nameEn, hobby.nameAr));
    }
    result.sort((a, b) => a.nameEn.compareTo(b.nameEn));
    return result;
  }

  @override
  Future<Community?> getCommunity(String hobbyId) async {
    for (final hobby in mockHobbies()) {
      if (hobby.id == hobbyId) {
        return _build(hobby.id, hobby.slug, hobby.nameEn, hobby.nameAr);
      }
    }
    return null;
  }

  @override
  Future<List<String>> getJoinedHobbyIds() async {
    final me = _currentUser();
    return [
      for (final hobbyId in _store.members.keys)
        if (_store.members[hobbyId]!.contains(me)) hobbyId,
    ];
  }

  @override
  Future<void> joinCommunity(String hobbyId) async {
    final me = _signedInUser();
    if (await getCommunity(hobbyId) == null) {
      throw CommunityException(CommunityError.notFound);
    }
    final members = _store.members.putIfAbsent(hobbyId, () => []);
    if (!members.contains(me)) members.add(me);
  }

  @override
  Future<void> leaveCommunity(String hobbyId) async {
    final me = _signedInUser();
    _store.members[hobbyId]?.remove(me);
  }

  @override
  Future<List<String>> getMemberIds(String hobbyId) async {
    return List.of(_store.members[hobbyId] ?? []);
  }

  // The signed-in user's id, or an error when nobody is signed in.
  String _signedInUser() {
    final me = _currentUser();
    if (me.isEmpty) throw CommunityException(CommunityError.notSignedIn);
    return me;
  }
}
