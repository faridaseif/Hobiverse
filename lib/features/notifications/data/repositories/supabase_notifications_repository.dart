// Owner: M4.
import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_notification.dart';
import 'notifications_repository.dart';

/// Real notifications in Supabase. Row Level Security shows you only
/// your own; new ones arrive live through Supabase Realtime.
class SupabaseNotificationsRepository implements NotificationsRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseNotificationsRepository(this._client);

  final SupabaseClient _client;

  // The signed-in user's id.
  String get _me {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Please sign in first');
    return user.id;
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    final rows = await _client
        .from('notifications')
        .select()
        .eq('user_id', _me)
        .order('created_at', ascending: false)
        .limit(50);
    return [
      for (final row in rows)
        if (AppNotification.isKnown(row)) AppNotification.fromMap(row),
    ];
  }

  @override
  Stream<AppNotification> watchNew() {
    final controller = StreamController<AppNotification>();
    final channel = _client
        .channel('notifications:$_me')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: _me,
          ),
          callback: (payload) {
            if (!AppNotification.isKnown(payload.newRecord)) return;
            controller.add(AppNotification.fromMap(payload.newRecord));
          },
        )
        .subscribe();
    controller.onCancel = () => _client.removeChannel(channel);
    return controller.stream;
  }

  @override
  Future<void> markRead(String id) async {
    await _client.from('notifications').update(
        {'read_at': DateTime.now().toUtc().toIso8601String()}).eq('id', id);
  }

  @override
  Future<void> markAllRead() async {
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', _me)
        .isFilter('read_at', null);
  }

  @override
  Future<void> delete(String id) async {
    await _client.from('notifications').delete().eq('id', id);
  }
}
