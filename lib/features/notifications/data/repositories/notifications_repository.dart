import '../models/app_notification.dart';

/// CONTRACT for notifications. Owner: M4.
/// Database triggers create every notification; the app only reads,
/// marks as read and deletes them.
abstract class NotificationsRepository {
  /// Your latest notifications, newest first.
  Future<List<AppNotification>> getNotifications();

  /// Sends each new notification for you as it is created (Realtime).
  Stream<AppNotification> watchNew();

  /// Marks one notification as read.
  Future<void> markRead(String id);

  /// Marks all your notifications as read.
  Future<void> markAllRead();

  /// Deletes one notification.
  Future<void> delete(String id);
}
