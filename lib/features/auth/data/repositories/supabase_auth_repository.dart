import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_repository.dart';

/// The real implementation backed by Supabase. Owner: M4.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;
}
