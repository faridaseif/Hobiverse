import 'package:supabase_flutter/supabase_flutter.dart';

import 'listings_repository.dart';

/// The real implementation backed by Supabase. Owner: M1.
class SupabaseListingsRepository implements ListingsRepository {
  SupabaseListingsRepository(this._client);
  final SupabaseClient _client;
}
