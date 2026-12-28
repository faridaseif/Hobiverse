// Owner: M4.
import 'dart:async';

import '../../../../core/constants/enums.dart';
import '../models/app_notification.dart';
import 'notifications_repository.dart';

/// Sample notifications for Farida, matching the other mock data
/// (chat-1 is Salma's chat, offer-1 is Youssef's swap offer).
class MockNotificationsRepository implements NotificationsRepository {
  /// Creates the repository. [currentUser] says who "me" is right now.
  MockNotificationsRepository({required this.currentUser});

  final String Function() currentUser;
  final _incoming = StreamController<AppNotification>.broadcast();

  // Each user's notifications, newest first.
  late final Map<String, List<AppNotification>> _byUser = {
    'user-farida': [
      _make('n1', 'user-salma', NotificationType.message, 'chat-1', 10),
      _make('n2', 'user-youssef', NotificationType.swapOffer, 'offer-1', 55),
      _make('n3', 'user-mariam', NotificationType.follow, null, 180),
      _make('n4', 'user-omar', NotificationType.like, 'post-6', 300,
          read: true),
      _make('n5', 'user-salma', NotificationType.comment, 'post-6', 1500,
          read: true),
      _make('n7', 'user-salma', NotificationType.rsvp, 'event-6', 2100,
          read: true),
      _make('n6', 'user-salma', NotificationType.review, 'review-1', 4000,
          read: true),
    ],
  };

  // One sample notification, [minutes] ago.
  static AppNotification _make(String id, String actor, NotificationType type,
      String? entity, int minutes,
      {bool read = false}) {
    final time = DateTime.now().subtract(Duration(minutes: minutes));
    return AppNotification(
      id: id,
      actorId: actor,
      type: type,
      entityId: entity,
      readAt: read ? time : null,
      createdAt: time,
    );
  }

  // The current user's list (created empty the first time).
  List<AppNotification> get _mine =>
      _byUser.putIfAbsent(currentUser(), () => []);

  @override
  Future<List<AppNotification>> getNotifications() async => List.of(_mine);

  @override
  Stream<AppNotification> watchNew() => _incoming.stream;

  @override
  Future<void> markRead(String id) async {
    final list = _mine;
    for (var i = 0; i < list.length; i++) {
      if (list[i].id == id) list[i] = list[i].markedRead();
    }
  }

  @override
  Future<void> markAllRead() async {
    final list = _mine;
    for (var i = 0; i < list.length; i++) {
      list[i] = list[i].markedRead();
    }
  }

  @override
  Future<void> delete(String id) async {
    _mine.removeWhere((n) => n.id == id);
  }
}
