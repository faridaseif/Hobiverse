// Owner: M3.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/hobby.dart';
import '../models/hobby_guide.dart';
import 'hobbies_repository.dart';

/// The real hobbies and guides, read from Supabase.
/// Every error is thrown as an Exception with a short message.
class SupabaseHobbiesRepository implements HobbiesRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseHobbiesRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Hobby>> getHobbies() async {
    try {
      final rows = await _client
          .from('hobbies')
          .select()
          .order('name_en', ascending: true);
      return [for (final row in rows) Hobby.fromMap(row)];
    } catch (e) {
      throw Exception('Could not load hobbies');
    }
  }

  @override
  Future<List<HobbyGuide>> getGuides() async {
    try {
      final rows = await _client
          .from('hobby_guides')
          .select()
          .order('position', ascending: true);
      // Keep only the first guide of each hobby.
      final guides = <HobbyGuide>[];
      final seen = <String>{};
      for (final row in rows) {
        final guide = HobbyGuide.fromMap(row);
        if (seen.add(guide.hobbyId)) guides.add(guide);
      }
      return guides;
    } catch (e) {
      throw Exception('Could not load the guides');
    }
  }

  @override
  Future<HobbyGuide?> getGuide(String hobbyId) async {
    try {
      final row = await _client
          .from('hobby_guides')
          .select()
          .eq('hobby_id', hobbyId)
          .order('position', ascending: true)
          .limit(1)
          .maybeSingle();
      return row == null ? null : HobbyGuide.fromMap(row);
    } catch (e) {
      throw Exception('Could not load the guide');
    }
  }
}
