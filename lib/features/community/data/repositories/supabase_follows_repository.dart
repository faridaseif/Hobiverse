import 'package:supabase_flutter/supabase_flutter.dart';

import 'follows_repository.dart';

/// The real implementation backed by Supabase. Owner: M2.
class SupabaseFollowsRepository implements FollowsRepository {
  SupabaseFollowsRepository(this._client);
  final SupabaseClient _client;
}
