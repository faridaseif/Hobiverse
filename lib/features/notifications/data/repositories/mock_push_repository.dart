// Owner: M4.
import '../models/notification_settings.dart';
import 'push_repository.dart';

/// Keeps the settings and tokens in memory, for the tests.
class MockPushRepository implements PushRepository {
  NotificationSettings settings = const NotificationSettings();

  /// Each registered token with its language.
  final Map<String, String> tokens = {};

  /// Set it to make saving fail.
  bool fails = false;

  @override
  Future<NotificationSettings> getSettings() async => settings;

  @override
  Future<void> saveSettings(NotificationSettings settings) async {
    if (fails) throw Exception('no internet');
    this.settings = settings;
  }

  @override
  Future<void> register(String token, String language) async =>
      tokens[token] = language;

  @override
  Future<void> unregister(String token) async {
    if (fails) throw Exception('no internet');
    tokens.remove(token);
  }
}
