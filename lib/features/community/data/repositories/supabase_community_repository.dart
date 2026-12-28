// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../onboarding/data/repositories/user_hobbies_repository.dart';
import '../models/community.dart';
import 'community_repository.dart';
import 'supabase_community_helpers.dart';

/// Communities from Supabase: one per row of the shared hobbies table,
/// with a post count. Membership is the user's hobbies, read and saved only
/// through M3's [UserHobbiesRepository].
class SupabaseCommunityRepository implements CommunityRepository {
  /// Uses the client from supabaseProvider and M3's hobbies repository.
  SupabaseCommunityRepository(this._client, this._hobbies);
  final SupabaseClient _client;
  final UserHobbiesRepository _hobbies;

  /// Builds communities from hobby rows and (hobby_id) post rows.
  /// [members] are the user ids of each hobby; [me] is the signed-in user.
  static List<Community> communitiesFromRows(
    List<Map<String, dynamic>> hobbies,
    List<Map<String, dynamic>> posts,
    Map<String, List<String>> members,
    String? me,
  ) {
    return [
      for (final hobby in hobbies)
        Community.fromMap({
          ...hobby,
          'post_count': posts.where((p) => p['hobby_id'] == hobby['id']).length,
          'member_count': (members[hobby['id']] ?? []).length,
          'is_joined': (members[hobby['id']] ?? []).contains(me),
        }),
    ];
  }

  // Loads hobbies (optionally one, or matching [search]) and their counts.
  Future<List<Community>> _load({String? hobbyId, String? search}) async {
    try {
      var hobbiesQuery =
          _client.from('hobbies').select('id, slug, name_en, name_ar');
      if (hobbyId != null) hobbiesQuery = hobbiesQuery.eq('id', hobbyId);
      final text = cleanSearch(search);
      if (text.isNotEmpty) {
        hobbiesQuery =
            hobbiesQuery.or('name_en.ilike.%$text%,name_ar.ilike.%$text%');
      }
      final hobbies = await hobbiesQuery.order('name_en', ascending: true);
      var postsQuery = _client.from('posts').select('hobby_id');
      if (hobbyId != null) postsQuery = postsQuery.eq('hobby_id', hobbyId);
      final posts = await postsQuery;
      final members = await _hobbies.getMembersByHobby();
      final me = _client.auth.currentUser?.id;
      return communitiesFromRows(hobbies, posts, members, me);
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<List<Community>> getCommunities({String? searchText}) {
    return _load(search: searchText);
  }

  @override
  Future<Community?> getCommunity(String hobbyId) async {
    final found = await _load(hobbyId: hobbyId);
    return found.isEmpty ? null : found.single;
  }

  @override
  Future<List<String>> getJoinedHobbyIds() async {
    signedInUserId(_client);
    try {
      return await _hobbies.getMyHobbyIds();
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<void> joinCommunity(String hobbyId) async {
    signedInUserId(_client);
    try {
      await _hobbies.addMyHobby(hobbyId);
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<void> leaveCommunity(String hobbyId) async {
    signedInUserId(_client);
    try {
      await _hobbies.removeMyHobby(hobbyId);
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<List<String>> getMemberIds(String hobbyId) async {
    try {
      final members = await _hobbies.getMembersByHobby();
      return [...?members[hobbyId]];
    } catch (e) {
      throw communityError(e);
    }
  }
}
