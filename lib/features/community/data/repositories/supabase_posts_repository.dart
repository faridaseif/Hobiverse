import 'package:supabase_flutter/supabase_flutter.dart';

import 'posts_repository.dart';

/// The real implementation backed by Supabase. Owner: M2.
class SupabasePostsRepository implements PostsRepository {
  SupabasePostsRepository(this._client);
  final SupabaseClient _client;
}
