// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/community.dart';
import 'community_repository.dart';

/// The real implementation backed by Supabase. Filled in during Phase 7:
/// communities come from the shared hobbies table; membership waits for
/// approval to use user_hobbies (M4).
class SupabaseCommunityRepository implements CommunityRepository {
  /// Uses the client from supabaseProvider.
  SupabaseCommunityRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<Community>> getCommunities({String? searchText}) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Community?> getCommunity(String hobbyId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<List<String>> getJoinedHobbyIds() =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> joinCommunity(String hobbyId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> leaveCommunity(String hobbyId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<List<String>> getMemberIds(String hobbyId) =>
      throw UnimplementedError('Phase 7');
}
