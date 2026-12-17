// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import 'follows_repository.dart';

/// The real implementation backed by Supabase (follows table). Phase 7.
class SupabaseFollowsRepository implements FollowsRepository {
  /// Uses the client from supabaseProvider.
  SupabaseFollowsRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> follow(String userId) => throw UnimplementedError('Phase 7');

  @override
  Future<void> unfollow(String userId) => throw UnimplementedError('Phase 7');

  @override
  Future<bool> isFollowing(String userId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<List<String>> getFollowerIds(String userId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<List<String>> getFollowingIds(String userId) =>
      throw UnimplementedError('Phase 7');
}
