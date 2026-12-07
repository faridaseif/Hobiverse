import 'package:supabase_flutter/supabase_flutter.dart';

import 'location_repository.dart';

/// The real implementation backed by Supabase. Owner: M4.
class SupabaseLocationRepository implements LocationRepository {
  SupabaseLocationRepository(this._client);
  final SupabaseClient _client;
}
