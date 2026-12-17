// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/app_notification.dart';
import '../../data/repositories/mock_notifications_repository.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../data/repositories/supabase_notifications_repository.dart';

/// The notifications repository: mock in mock mode, else Supabase.
final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  if (useMockData) {
    return MockNotificationsRepository(
      currentUser: () => ref.read(authProvider) ?? '',
    );
  }
  return SupabaseNotificationsRepository(ref.watch(supabaseProvider));
});

/// Your notifications, newest first, kept live while signed in.
final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

/// Loads the notifications and adds new ones as they arrive.
class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  /// Loads the list for whoever is signed in.
  @override
  Future<List<AppNotification>> build() async {
    final userId = ref.watch(authProvider);
    if (userId == null) return [];
    final repository = ref.watch(notificationsRepositoryProvider);
    final subscription = repository.watchNew().listen((notification) {
      state = AsyncData([notification, ...state.value ?? []]);
    });
    ref.onDispose(subscription.cancel);
    return repository.getNotifications();
  }

  // Replaces one notification in the list.
  void _replace(String id, AppNotification Function(AppNotification) change) {
    final list = state.value ?? [];
    state = AsyncData([for (final n in list) n.id == id ? change(n) : n]);
  }

  /// Marks one as read (the list updates right away).
  Future<void> markRead(String id) async {
    _replace(id, (n) => n.markedRead());
    await ref.read(notificationsRepositoryProvider).markRead(id);
  }

  /// Marks every notification as read.
  Future<void> markAllRead() async {
    final list = state.value ?? [];
    state = AsyncData([for (final n in list) n.markedRead()]);
    await ref.read(notificationsRepositoryProvider).markAllRead();
  }

  /// Deletes one; throws an Exception if the database refuses.
  Future<void> delete(String id) async {
    final list = state.value ?? [];
    state = AsyncData([
      for (final n in list)
        if (n.id != id) n
    ]);
    await ref.read(notificationsRepositoryProvider).delete(id);
  }
}

/// How many notifications are unread, for the bell's badge.
final unreadNotificationsProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? [];
  var count = 0;
  for (final n in list) {
    if (!n.isRead) count++;
  }
  return count;
});
