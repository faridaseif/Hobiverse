// Owner: M4.
import '../../../../core/constants/enums.dart';

/// One notification (a row of the notifications table). It has no text:
/// the app writes it from [type] and [actorId] in the user's language.
class AppNotification {
  /// Creates a notification.
  AppNotification({
    required this.id,
    required this.actorId,
    required this.type,
    required this.entityId,
    required this.readAt,
    required this.createdAt,
  });

  final String id;
  final String actorId; // who did it
  final NotificationType type;
  // What to open: message -> chat, swapOffer -> offer, comment/like -> post,
  // rsvp -> event, review -> review, follow -> null (the actor's profile).
  final String? entityId;
  final DateTime? readAt;
  final DateTime createdAt;

  /// True once the user has opened or marked it.
  bool get isRead => readAt != null;

  // 'swap_offer' in the database is swapOffer in Dart.
  static NotificationType _typeFrom(String value) {
    if (value == 'swap_offer') return NotificationType.swapOffer;
    return NotificationType.values.byName(value);
  }

  // The database spelling of a type.
  static String _typeTo(NotificationType type) {
    return type == NotificationType.swapOffer ? 'swap_offer' : type.name;
  }

  /// Builds a notification from a database row.
  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final read = map['read_at'] as String?;
    return AppNotification(
      id: map['id'] as String,
      actorId: map['actor_id'] as String,
      type: _typeFrom(map['type'] as String),
      entityId: map['entity_id'] as String?,
      readAt: read == null ? null : DateTime.parse(read).toLocal(),
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }

  /// Turns the notification back into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'actor_id': actorId,
      'type': _typeTo(type),
      'entity_id': entityId,
      'read_at': readAt?.toUtc().toIso8601String(),
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  /// A read copy of this notification.
  AppNotification markedRead() {
    return AppNotification(
      id: id,
      actorId: actorId,
      type: type,
      entityId: entityId,
      readAt: readAt ?? DateTime.now(),
      createdAt: createdAt,
    );
  }
}
