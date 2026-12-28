import '../models/notification_settings.dart';

/// CONTRACT for what the database knows about push. Owner: M4.
abstract class PushRepository {
  /// Your settings; everything on when you never changed them.
  Future<NotificationSettings> getSettings();

  /// Saves your settings.
  Future<void> saveSettings(NotificationSettings settings);

  /// Sends this phone's pushes to you, in [language] ('en' or 'ar').
  Future<void> register(String token, String language);

  /// Stops sending pushes to this phone. Call it before signing out.
  Future<void> unregister(String token);
}
