import 'package:supabase_flutter/supabase_flutter.dart';

import 'starter_kit_repository.dart';

/// The real implementation backed by Supabase. Owner: M3.
class SupabaseStarterKitRepository implements StarterKitRepository {
  SupabaseStarterKitRepository(this._client);
  final SupabaseClient _client;
}
