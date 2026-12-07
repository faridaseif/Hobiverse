import 'package:supabase_flutter/supabase_flutter.dart';

import 'swap_offers_repository.dart';

/// The real implementation backed by Supabase. Owner: M1.
class SupabaseSwapOffersRepository implements SwapOffersRepository {
  SupabaseSwapOffersRepository(this._client);
  final SupabaseClient _client;
}
