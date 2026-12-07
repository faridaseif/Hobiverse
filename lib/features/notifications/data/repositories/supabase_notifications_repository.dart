import 'package:supabase_flutter/supabase_flutter.dart';

import 'notifications_repository.dart';

/// The real implementation backed by Supabase. Owner: M4.
class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository(this._client);
  final SupabaseClient _client;
}
