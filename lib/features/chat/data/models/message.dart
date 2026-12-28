// Owner: M4.
/// One message in a chat (a row of the messages table).
class Message {
  /// Creates a message.
  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.createdAt,
    this.imagePath,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String body; // empty when the message is only a photo
  final String? imagePath; // object path in the chat-images bucket
  final DateTime createdAt;

  /// Builds a message from a database row.
  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as String,
      body: map['body'] as String? ?? '',
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }

  /// The columns the app sends when it saves a new message.
  Map<String, dynamic> toMap() {
    return {
      'conversation_id': conversationId,
      'sender_id': senderId,
      'body': body.isEmpty ? null : body,
      'image_path': imagePath,
    };
  }
}
