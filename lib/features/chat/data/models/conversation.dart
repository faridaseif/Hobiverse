// Owner: M4.
/// A chat between you and one other user, maybe about a listing.
/// Built from the conversations and conversation_members tables plus
/// the latest message, so the inbox can show everything in one row.
class Conversation {
  /// Creates a conversation.
  Conversation({
    required this.id,
    required this.otherUserId,
    required this.listingId,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.isUnread,
    this.lastIsPhoto = false,
  });

  final String id;
  final String otherUserId;
  final String? listingId; // null for a chat that isn't about a listing
  final String? lastMessage; // null before anyone writes
  final bool lastIsPhoto; // the latest message is a photo without text
  final DateTime? lastMessageAt;
  final bool isUnread; // the other person wrote after you last opened it

  /// Builds a conversation from a conversations row (with its members),
  /// seen by [myId].
  factory Conversation.fromMap(
    Map<String, dynamic> map, {
    required String myId,
    String? lastMessage,
    bool isUnread = false,
    bool lastIsPhoto = false,
  }) {
    var otherId = '';
    for (final member in map['conversation_members'] as List) {
      if (member['user_id'] != myId) otherId = member['user_id'] as String;
    }
    final last = map['last_message_at'] as String?;
    return Conversation(
      id: map['id'] as String,
      otherUserId: otherId,
      listingId: map['listing_id'] as String?,
      lastMessage: lastMessage,
      lastMessageAt: last == null ? null : DateTime.parse(last).toLocal(),
      isUnread: isUnread,
      lastIsPhoto: lastIsPhoto,
    );
  }

  /// The conversations row (only the app's view; it is never saved).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listing_id': listingId,
      'last_message_at': lastMessageAt?.toUtc().toIso8601String(),
    };
  }
}
