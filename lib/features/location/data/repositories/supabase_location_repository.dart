// Owner: M4.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/governorate.dart';
import 'location_repository.dart';

/// Reads the governorates table (readable even before sign-in).
class SupabaseLocationRepository implements LocationRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseLocationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Governorate>> getGovernorates() async {
    final rows = await _client
        .from('governorates')
        .select()
        .order('id', ascending: true);
    return [for (final row in rows) Governorate.fromMap(row)];
  }
}
