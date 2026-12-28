// Owner: M4.
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/app_notification.dart';
import 'push_service.dart';

/// Real pushes through Firebase Cloud Messaging, on Android only.
/// Android shows them by itself while the app is closed or in the background.
///
/// The newer register() of this package gives an installation id instead of a
/// token. The server sends to tokens, so the token methods are used on purpose.
class FirebasePushService implements PushService {
  bool _isStarted = false;

  /// The FIREBASE_... values of .env are built into the Android app, so
  /// without them there is nothing to start.
  @override
  bool get isSupported =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      (dotenv.maybeGet('FIREBASE_APP_ID') ?? '').isNotEmpty;

  @override
  Future<void> start() async {
    if (_isStarted) return;
    await Firebase.initializeApp();
    _isStarted = true;
  }

  @override
  Future<bool> isAllowed({bool ask = false}) async {
    final messaging = FirebaseMessaging.instance;
    final settings = ask
        ? await messaging.requestPermission()
        : await messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> tokenChanges() => FirebaseMessaging.instance.onTokenRefresh;

  // The notification inside a push, or null when it isn't one of ours.
  static AppNotification? _read(RemoteMessage? message) {
    if (message == null) return null;
    return AppNotification.fromPush(message.data);
  }

  // Leaves out the pushes that can't be read.
  static Stream<AppNotification> _readAll(Stream<RemoteMessage> all) async* {
    await for (final message in all) {
      final notification = _read(message);
      if (notification != null) yield notification;
    }
  }

  @override
  Stream<AppNotification> received() => _readAll(FirebaseMessaging.onMessage);

  @override
  Stream<AppNotification> opened() =>
      _readAll(FirebaseMessaging.onMessageOpenedApp);

  @override
  Future<AppNotification?> openedAtStart() async =>
      _read(await FirebaseMessaging.instance.getInitialMessage());

  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => FirebaseMessaging.instance.deleteToken();
}
