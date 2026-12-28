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
  // rsvp and eventReminder -> event, review -> review, follow -> null (the actor's profile).
  final String? entityId;
  final DateTime? readAt;
  final DateTime createdAt;

  /// True once the user has opened or marked it.
  bool get isRead => readAt != null;

  // 'swap_offer' in the database is swapOffer in Dart. Null for a type that
  // only a newer version of the app knows.
  static NotificationType? _typeFrom(String? value) {
    if (value == 'swap_offer') return NotificationType.swapOffer;
    if (value == 'event_reminder') return NotificationType.eventReminder;
    return NotificationType.values.asNameMap()[value];
  }

  /// False for a row with a type this version of the app doesn't know.
  static bool isKnown(Map<String, dynamic> map) =>
      _typeFrom(map['type'] as String?) != null;

  /// Reads the data of a push, or gives null when it isn't one of ours.
  static AppNotification? fromPush(Map<String, dynamic> data) {
    final type = _typeFrom(data['type'] as String?);
    final id = data['id'] as String?;
    final actorId = data['actor_id'] as String?;
    if (type == null || id == null || actorId == null) return null;
    final entityId = data['entity_id'] as String? ?? '';
    return AppNotification(
      id: id,
      actorId: actorId,
      type: type,
      entityId: entityId.isEmpty ? null : entityId,
      readAt: null,
      createdAt: DateTime.now(),
    );
  }

  // The database spelling of a type.
  static String _typeTo(NotificationType type) {
    if (type == NotificationType.eventReminder) return 'event_reminder';
    return type == NotificationType.swapOffer ? 'swap_offer' : type.name;
  }

  /// Builds a notification from a database row.
  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final read = map['read_at'] as String?;
    return AppNotification(
      id: map['id'] as String,
      actorId: map['actor_id'] as String,
      type: _typeFrom(map['type'] as String)!,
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
