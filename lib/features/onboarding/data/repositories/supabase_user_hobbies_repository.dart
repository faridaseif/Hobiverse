// Owner: M3.
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_hobbies_repository.dart';

/// The real user_hobbies rows in Supabase. RLS lets you write only your own.
/// Every error is thrown as an Exception with a short message.
class SupabaseUserHobbiesRepository implements UserHobbiesRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseUserHobbiesRepository(this._client);

  final SupabaseClient _client;

  // The signed-in user's id.
  String get _me {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Please sign in first');
    return user.id;
  }

  @override
  Future<List<String>> getMyHobbyIds() async {
    try {
      final rows = await _client
          .from('user_hobbies')
          .select('hobby_id')
          .eq('user_id', _me);
      return [for (final row in rows) row['hobby_id'] as String];
    } catch (e) {
      throw Exception('Could not load your hobbies');
    }
  }

  @override
  Future<void> saveMyHobbies(List<String> hobbyIds) async {
    try {
      final me = _me;
      // Remove the old choices, then add the new ones.
      await _client.from('user_hobbies').delete().eq('user_id', me);
      if (hobbyIds.isEmpty) return;
      await _client.from('user_hobbies').insert([
        for (final id in hobbyIds) {'user_id': me, 'hobby_id': id},
      ]);
    } catch (e) {
      throw Exception('Could not save your hobbies');
    }
  }
}
