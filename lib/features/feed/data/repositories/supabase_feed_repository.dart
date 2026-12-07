import 'package:supabase_flutter/supabase_flutter.dart';

import 'feed_repository.dart';

/// The real implementation backed by Supabase. Owner: M3.
class SupabaseFeedRepository implements FeedRepository {
  SupabaseFeedRepository(this._client);
  final SupabaseClient _client;
}
