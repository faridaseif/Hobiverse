import 'package:supabase_flutter/supabase_flutter.dart';

import 'reviews_repository.dart';

/// The real implementation backed by Supabase. Owner: M1.
class SupabaseReviewsRepository implements ReviewsRepository {
  SupabaseReviewsRepository(this._client);
  final SupabaseClient _client;
}
