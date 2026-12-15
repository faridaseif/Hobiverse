// Owner: M4.
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/storage_buckets.dart';
import '../models/profile.dart';
import 'profile_repository.dart';

/// Real profiles in Supabase. The profile row is created by a database
/// trigger at sign-up, so this only reads and updates it.
class SupabaseProfileRepository implements ProfileRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile?> getProfile(String userId) async {
    final row =
        await _client.from('profiles').select().eq('id', userId).maybeSingle();
    return row == null ? null : Profile.fromMap(row);
  }

  @override
  Future<Profile> updateProfile(Profile profile) async {
    try {
      final row = await _client
          .from('profiles')
          .update(profile.toMap())
          .eq('id', profile.id)
          .select()
          .single();
      return Profile.fromMap(row);
    } on PostgrestException catch (e) {
      // 23505 = unique_violation: someone else has this username.
      if (e.code == '23505') throw Exception('This username is taken');
      throw Exception(e.message);
    }
  }

  @override
  Future<String> uploadAvatar(String userId, String filePath) async {
    // A new name each time, so the old photo isn't shown from the cache.
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    try {
      await _client.storage
          .from(StorageBuckets.avatars)
          .upload(path, File(filePath));
    } on StorageException catch (e) {
      throw Exception(e.message);
    }
    return _client.storage.from(StorageBuckets.avatars).getPublicUrl(path);
  }
}
