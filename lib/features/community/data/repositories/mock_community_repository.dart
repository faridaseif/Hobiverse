// Owner: M2.
// DEV ONLY: the hobby list comes from M1's mock data until M3's
// HobbiesRepository is ready.
import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import '../../../onboarding/data/repositories/user_hobbies_repository.dart';
import '../models/community.dart';
import '../models/community_exception.dart';
import 'community_repository.dart';
import 'mock_community_store.dart';

/// Keeps communities in memory. Joining one adds it to your hobbies, which
/// M3's repository stores, so the feed and onboarding show the same list.
class MockCommunityRepository implements CommunityRepository {
  /// [currentUser] says who is signed in ('' means nobody).
  MockCommunityRepository(this._store, this._hobbies, this._currentUser);

  final MockCommunityStore _store;
  final UserHobbiesRepository _hobbies;
  final String Function() _currentUser;

  // Builds a community with its counts for the signed-in user.
  Future<Community> _build(
    String hobbyId,
    String slug,
    String nameEn,
    String nameAr,
  ) async {
    final members = await getMemberIds(hobbyId);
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
      result.add(
        await _build(hobby.id, hobby.slug, hobby.nameEn, hobby.nameAr),
      );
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
  Future<List<String>> getJoinedHobbyIds() => _hobbies.getMyHobbyIds();

  @override
  Future<void> joinCommunity(String hobbyId) async {
    _checkSignedIn();
    if (await getCommunity(hobbyId) == null) {
      throw CommunityException(CommunityError.notFound);
    }
    await _hobbies.addMyHobby(hobbyId);
  }

  @override
  Future<void> leaveCommunity(String hobbyId) async {
    _checkSignedIn();
    await _hobbies.removeMyHobby(hobbyId);
  }

  @override
  Future<List<String>> getMemberIds(String hobbyId) async {
    final members = await _hobbies.getMembersByHobby();
    return [...?members[hobbyId]];
  }

  // Throws when nobody is signed in.
  void _checkSignedIn() {
    if (_currentUser().isEmpty) {
      throw CommunityException(CommunityError.notSignedIn);
    }
  }
}
