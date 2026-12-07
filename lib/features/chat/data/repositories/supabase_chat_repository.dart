import 'package:supabase_flutter/supabase_flutter.dart';

import 'chat_repository.dart';

/// The real implementation backed by Supabase. Owner: M4.
class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._client);
  final SupabaseClient _client;
}
