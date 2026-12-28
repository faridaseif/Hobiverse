// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../data/models/notification_settings.dart';
import '../../data/repositories/mock_push_repository.dart';
import '../../data/repositories/push_repository.dart';
import '../../data/repositories/supabase_push_repository.dart';
import '../../data/services/firebase_push_service.dart';
import '../../data/services/mock_push_service.dart';
import '../../data/services/push_service.dart';

/// Push on this device: a pretend phone in mock mode, else Firebase.
final pushServiceProvider = Provider<PushService>(
    (ref) => useMockData ? MockPushService() : FirebasePushService());

/// Push settings and tokens: in memory in mock mode, else Supabase.
final pushRepositoryProvider = Provider<PushRepository>((ref) {
  if (useMockData) return MockPushRepository();
  return SupabasePushRepository(ref.watch(supabaseProvider));
});

/// Which pushes you want.
final notificationSettingsProvider = AsyncNotifierProvider.autoDispose<
    NotificationSettingsNotifier, NotificationSettings>(
  NotificationSettingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads and saves the push settings.
class NotificationSettingsNotifier extends AsyncNotifier<NotificationSettings> {
  /// Loads your settings.
  @override
  Future<NotificationSettings> build() =>
      ref.watch(pushRepositoryProvider).getSettings();

  /// Shows [settings] right away and saves them. When that fails the old ones
  /// come back and the error is thrown.
  Future<void> save(NotificationSettings settings) async {
    final old = state;
    state = AsyncData(settings);
    try {
      await ref.read(pushRepositoryProvider).saveSettings(settings);
    } catch (_) {
      if (ref.mounted) state = old;
      rethrow;
    }
  }
}

/// Stops pushes to this phone. Signing out calls it first, while the database
/// still knows who is asking. It never throws: signing out goes on.
final stopPushProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final service = ref.read(pushServiceProvider);
    if (!service.isSupported) return;
    final repository = ref.read(pushRepositoryProvider);
    try {
      await service.start();
      final token = await service.getToken();
      if (token != null) {
        await repository.unregister(token).timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Deleting the token below also stops them.
    }
    try {
      await service.deleteToken().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Without internet; the next sign-in moves the token to that person.
    }
  };
});
