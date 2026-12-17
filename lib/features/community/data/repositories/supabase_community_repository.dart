// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/community.dart';
import 'community_repository.dart';
import 'supabase_community_helpers.dart';

/// Communities from Supabase: one per row of the shared hobbies table,
/// with counts from posts.
///
/// Membership is NOT saved yet. It belongs in user_hobbies (M4's table),
/// which needs M4's approval, so joins are kept in memory for this session.
/// Until then a community's members are the people who posted in it,
/// plus you if you joined.
class SupabaseCommunityRepository implements CommunityRepository {
  /// Uses the client from supabaseProvider.
  SupabaseCommunityRepository(this._client);
  final SupabaseClient _client;

  // The hobbies joined in this session (see the class comment).
  final Set<String> _joined = {};

  /// Builds communities from hobby rows and (hobby_id, author_id) post rows.
  /// [joined] are the hobby ids the signed-in user joined.
  static List<Community> communitiesFromRows(
    List<Map<String, dynamic>> hobbies,
    List<Map<String, dynamic>> posts,
    Set<String> joined,
    String? me,
  ) {
    return [
      for (final hobby in hobbies)
        Community.fromMap({
          ...hobby,
          'post_count': posts.where((p) => p['hobby_id'] == hobby['id']).length,
          'member_count':
              _members(hobby['id'] as String, posts, joined, me).length,
          'is_joined': joined.contains(hobby['id']),
        }),
    ];
  }

  // Everyone who posted in the hobby, plus you if you joined it.
  static Set<String> _members(
    String hobbyId,
    List<Map<String, dynamic>> posts,
    Set<String> joined,
    String? me,
  ) {
    return {
      for (final post in posts)
        if (post['hobby_id'] == hobbyId) post['author_id'] as String,
      if (me != null && joined.contains(hobbyId)) me,
    };
  }

  // Loads hobbies (optionally one, or matching [search]) and their posts.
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
      final hobbies = await hobbiesQuery.order('name_en');
      var postsQuery = _client.from('posts').select('hobby_id, author_id');
      if (hobbyId != null) postsQuery = postsQuery.eq('hobby_id', hobbyId);
      final posts = await postsQuery;
      final me = _client.auth.currentUser?.id;
      return communitiesFromRows(hobbies, posts, _joined, me);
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
    return _joined.toList();
  }

  @override
  Future<void> joinCommunity(String hobbyId) async {
    signedInUserId(_client);
    _joined.add(hobbyId);
  }

  @override
  Future<void> leaveCommunity(String hobbyId) async {
    signedInUserId(_client);
    _joined.remove(hobbyId);
  }

  @override
  Future<List<String>> getMemberIds(String hobbyId) async {
    try {
      final posts = await _client
          .from('posts')
          .select('hobby_id, author_id')
          .eq('hobby_id', hobbyId)
          .order('created_at');
      final me = _client.auth.currentUser?.id;
      return _members(hobbyId, posts, _joined, me).toList();
    } catch (e) {
      throw communityError(e);
    }
  }
}
