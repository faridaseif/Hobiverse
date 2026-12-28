// Owner: M4.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/notification_settings.dart';
import 'push_repository.dart';

/// Push settings and tokens in Supabase. Row Level Security keeps them yours.
class SupabasePushRepository implements PushRepository {
  /// Creates the repository with the app's Supabase client.
  SupabasePushRepository(this._client);

  final SupabaseClient _client;

  // The signed-in user's id.
  String get _me {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Please sign in first');
    return user.id;
  }

  @override
  Future<NotificationSettings> getSettings() async {
    final row = await _client
        .from('notification_settings')
        .select()
        .eq('user_id', _me)
        .maybeSingle();
    if (row == null) return const NotificationSettings();
    return NotificationSettings.fromMap(row);
  }

  // Creates or changes your row.
  Future<void> _save(Map<String, dynamic> columns) async {
    await _client.from('notification_settings').upsert({
      'user_id': _me,
      ...columns,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> saveSettings(NotificationSettings settings) =>
      _save(settings.toMap());

  @override
  Future<void> register(String token, String language) async {
    await _client.rpc('register_device_token', params: {
      'device_token': token,
      'device': 'android',
    });
    await _save({'language': language});
  }

  @override
  Future<void> unregister(String token) async {
    await _client.from('device_tokens').delete().eq('token', token);
  }
}
