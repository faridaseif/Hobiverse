import 'package:supabase_flutter/supabase_flutter.dart';

import 'hobbies_repository.dart';

/// The real implementation backed by Supabase. Owner: M3.
class SupabaseHobbiesRepository implements HobbiesRepository {
  SupabaseHobbiesRepository(this._client);
  final SupabaseClient _client;
}
