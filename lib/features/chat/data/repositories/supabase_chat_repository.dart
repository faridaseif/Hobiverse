// Owner: M4.
import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/storage_buckets.dart';
import '../../../../core/utils/photo_upload.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import 'chat_repository.dart';

/// Real chat in Supabase. Row Level Security lets you see only your own
/// chats; new messages arrive live through Supabase Realtime.
class SupabaseChatRepository implements ChatRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseChatRepository(this._client);

  final SupabaseClient _client;

  // The signed-in user's id.
  String get _me {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Please sign in first');
    return user.id;
  }

  @override
  Future<String> openConversation(String otherUserId,
      {String? listingId}) async {
    try {
      // The database function finds the chat or creates it safely.
      final id = await _client.rpc('open_conversation', params: {
        'other_user_id': otherUserId,
        'about_listing_id': listingId,
      });
      return id as String;
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<List<Conversation>> getConversations() async {
    final me = _me;
    // My membership rows, each with its chat and both members.
    final rows = await _client
        .from('conversation_members')
        .select('last_read_at, conversations(id, listing_id, last_message_at, '
            'conversation_members(user_id))')
        .eq('user_id', me);

    final result = <Conversation>[];
    for (final row in rows) {
      final chat = row['conversations'] as Map<String, dynamic>;
      // The latest message, for the preview line.
      final latest = await _client
          .from('messages')
          .select('body, image_path, sender_id, created_at')
          .eq('conversation_id', chat['id'] as String)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      final readAt = row['last_read_at'] as String?;
      var unread = false;
      if (latest != null && latest['sender_id'] != me) {
        unread = readAt == null ||
            DateTime.parse(readAt)
                .isBefore(DateTime.parse(latest['created_at'] as String));
      }
      result.add(Conversation.fromMap(
        chat,
        myId: me,
        lastMessage: latest?['body'] as String?,
        isUnread: unread,
        lastIsPhoto: latest != null && latest['body'] == null,
      ));
    }
    result.sort((a, b) {
      final aTime = a.lastMessageAt ?? DateTime(2000);
      final bTime = b.lastMessageAt ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
    return result;
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    final rows = await _client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);
    return [for (final row in rows) Message.fromMap(row)];
  }

  @override
  Future<Message> sendMessage(String conversationId, String body) async {
    try {
      final row = await _client
          .from('messages')
          .insert({
            'conversation_id': conversationId,
            'sender_id': _me,
            'body': body.trim(),
          })
          .select()
          .single();
      return Message.fromMap(row);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<Message> sendPhoto(String conversationId, String filePath) async {
    final bucket = _client.storage.from(StorageBuckets.chatImages);
    // The storage rules need {user}/{conversation}/ so both people can see it.
    final name = DateTime.now().microsecondsSinceEpoch;
    final path = await uploadPhoto(_client, StorageBuckets.chatImages,
        '$_me/$conversationId/$name', filePath);
    try {
      final row = await _client
          .from('messages')
          .insert({
            'conversation_id': conversationId,
            'sender_id': _me,
            'image_path': path,
          })
          .select()
          .single();
      return Message.fromMap(row);
    } catch (_) {
      // No message, so the photo must not stay behind.
      try {
        await bucket.remove([path]);
      } catch (_) {}
      rethrow;
    }
  }

  @override
  Future<String> getPhotoLink(String path) {
    const oneDay = 24 * 60 * 60;
    return _client.storage
        .from(StorageBuckets.chatImages)
        .createSignedUrl(path, oneDay);
  }

  @override
  Stream<Message> watchNewMessages(String conversationId) {
    final controller = StreamController<Message>();
    final channel = _client
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) =>
              controller.add(Message.fromMap(payload.newRecord)),
        )
        .subscribe();
    // Stop listening when the chat screen closes.
    controller.onCancel = () => _client.removeChannel(channel);
    return controller.stream;
  }

  @override
  Future<void> markRead(String conversationId) async {
    await _client
        .from('conversation_members')
        .update({'last_read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('conversation_id', conversationId)
        .eq('user_id', _me);
  }
}
