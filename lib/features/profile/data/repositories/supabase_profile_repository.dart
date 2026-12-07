import 'package:supabase_flutter/supabase_flutter.dart';

import 'profile_repository.dart';

/// The real implementation backed by Supabase. Owner: M4.
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);
  final SupabaseClient _client;
}
