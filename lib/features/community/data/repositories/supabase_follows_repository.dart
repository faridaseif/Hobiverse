// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/community_exception.dart';
import 'follows_repository.dart';
import 'supabase_community_helpers.dart';

/// Follows stored in Supabase. The table's check stops self-follows and
/// a trigger creates the "follow" notification.
class SupabaseFollowsRepository implements FollowsRepository {
  /// Uses the client from supabaseProvider.
  SupabaseFollowsRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> follow(String userId) async {
    final me = signedInUserId(_client);
    if (userId == me) throw CommunityException(CommunityError.selfFollow);
    try {
      await _client
          .from('follows')
          .insert({'follower_id': me, 'followee_id': userId});
    } catch (e) {
      if (isDuplicate(e)) return; // following twice does nothing
      throw communityError(e);
    }
  }

  @override
  Future<void> unfollow(String userId) async {
    final me = signedInUserId(_client);
    try {
      await _client
          .from('follows')
          .delete()
          .match({'follower_id': me, 'followee_id': userId});
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<bool> isFollowing(String userId) async {
    final me = signedInUserId(_client);
    try {
      final row = await _client
          .from('follows')
          .select('followee_id')
          .match({'follower_id': me, 'followee_id': userId}).maybeSingle();
      return row != null;
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<List<String>> getFollowerIds(String userId) {
    return _ids(match: 'followee_id', pick: 'follower_id', userId: userId);
  }

  @override
  Future<List<String>> getFollowingIds(String userId) {
    return _ids(match: 'follower_id', pick: 'followee_id', userId: userId);
  }

  // One column of the rows where [match] is [userId], newest first.
  Future<List<String>> _ids({
    required String match,
    required String pick,
    required String userId,
  }) async {
    try {
      final rows = await _client
          .from('follows')
          .select(pick)
          .eq(match, userId)
          .order('created_at', ascending: false);
      return [for (final row in rows) row[pick] as String];
    } catch (e) {
      throw communityError(e);
    }
  }
}
