import '../models/conversation.dart';
import '../models/message.dart';

/// CONTRACT for chat. Owner: M4.
/// Other members use ONLY this interface (usually through openChatWith in
/// chat_entry.dart), never the chat tables directly.
abstract class ChatRepository {
  /// Returns the id of your chat with [otherUserId] about [listingId],
  /// creating it the first time. One chat per pair of users per listing.
  Future<String> openConversation(String otherUserId, {String? listingId});

  /// Your chats, the most recent message first.
  Future<List<Conversation>> getConversations();

  /// The messages of one chat, oldest first.
  Future<List<Message>> getMessages(String conversationId);

  /// Sends a text message from you.
  Future<Message> sendMessage(String conversationId, String body);

  /// Sends a photo from you. [filePath] is the picked file.
  Future<Message> sendPhoto(String conversationId, String filePath);

  /// A temporary web address for a photo, from [Message.imagePath].
  /// Only the two people in the chat can get one.
  Future<String> getPhotoLink(String path);

  /// Sends every new message in the chat as it arrives (Supabase Realtime).
  Stream<Message> watchNewMessages(String conversationId);

  /// Marks the chat as read by you now.
  Future<void> markRead(String conversationId);
}
