import '../models/app_notification.dart';

/// CONTRACT for push messages on this device. Owner: M4.
abstract class PushService {
  /// False on the web, and when Firebase isn't set up in .env.
  bool get isSupported;

  /// Prepares Firebase. Call it before the methods below.
  Future<void> start();

  /// True when the person allowed notifications. With [ask] they are asked
  /// first, if Android still lets the app ask.
  Future<bool> isAllowed({bool ask = false});

  /// This phone's address for pushes, or null when it can't get one.
  Future<String?> getToken();

  /// Sends the new address whenever Google changes it.
  Stream<String> tokenChanges();

  /// Pushes that arrive while the app is on screen.
  Stream<AppNotification> received();

  /// Pushes the person tapped while the app was in the background.
  Stream<AppNotification> opened();

  /// The push that started the app, or null.
  Future<AppNotification?> openedAtStart();

  /// Makes this phone's address useless, for example after signing out.
  Future<void> deleteToken();
}
