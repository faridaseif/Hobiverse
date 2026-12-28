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
      final old = await getMyHobbyIds();
      final added = hobbyIds.where((id) => !old.contains(id)).toList();
      final removed = old.where((id) => !hobbyIds.contains(id)).toList();
      // Add first, so a failure in the middle never loses your hobbies.
      if (added.isNotEmpty) {
        await _client.from('user_hobbies').insert([
          for (final id in added) {'user_id': me, 'hobby_id': id},
        ]);
      }
      if (removed.isNotEmpty) {
        await _client
            .from('user_hobbies')
            .delete()
            .eq('user_id', me)
            .inFilter('hobby_id', removed);
      }
    } catch (e) {
      throw Exception('Could not save your hobbies');
    }
  }

  @override
  Future<void> addMyHobby(String hobbyId) async {
    final mine = await getMyHobbyIds();
    if (!mine.contains(hobbyId)) await saveMyHobbies([...mine, hobbyId]);
  }

  @override
  Future<void> removeMyHobby(String hobbyId) async {
    final mine = await getMyHobbyIds();
    mine.remove(hobbyId);
    await saveMyHobbies(mine);
  }

  @override
  Future<Map<String, List<String>>> getMembersByHobby() async {
    try {
      final rows =
          await _client.from('user_hobbies').select('hobby_id, user_id');
      final members = <String, List<String>>{};
      for (final row in rows) {
        final hobbyId = row['hobby_id'] as String;
        members.putIfAbsent(hobbyId, () => []).add(row['user_id'] as String);
      }
      return members;
    } catch (e) {
      throw Exception('Could not load your hobbies');
    }
  }
}
