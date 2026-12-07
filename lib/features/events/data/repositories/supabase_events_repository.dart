import 'package:supabase_flutter/supabase_flutter.dart';

import 'events_repository.dart';

/// The real implementation backed by Supabase. Owner: M2.
class SupabaseEventsRepository implements EventsRepository {
  SupabaseEventsRepository(this._client);
  final SupabaseClient _client;
}
