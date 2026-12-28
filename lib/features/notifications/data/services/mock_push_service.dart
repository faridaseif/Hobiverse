// Owner: M4.
import 'dart:async';

import '../models/app_notification.dart';
import 'push_service.dart';

/// A pretend phone for the tests.
class MockPushService implements PushService {
  /// Creates the phone. The app has no push in mock mode, so [isSupported]
  /// is false unless a test asks for it.
  MockPushService({this.isSupported = false, this.allowed = true});

  @override
  final bool isSupported;
  bool allowed;
  String? token = 'phone-1';
  AppNotification? startedBy;
  final tokens = StreamController<String>.broadcast();
  final incoming = StreamController<AppNotification>.broadcast();
  final taps = StreamController<AppNotification>.broadcast();

  @override
  Future<void> start() async {}

  @override
  Future<bool> isAllowed({bool ask = false}) async => allowed;

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> tokenChanges() => tokens.stream;

  @override
  Stream<AppNotification> received() => incoming.stream;

  @override
  Stream<AppNotification> opened() => taps.stream;

  @override
  Future<AppNotification?> openedAtStart() async {
    final notification = startedBy;
    startedBy = null; // told once
    return notification;
  }

  @override
  Future<void> deleteToken() async => token = null;
}
