// Owner: M4.
import 'dart:async';

import '../models/conversation.dart';
import '../models/message.dart';
import 'chat_repository.dart';

/// Chats kept in memory, with a few sample conversations about the
/// marketplace's sample listings. Uses the same fake user ids.
class MockChatRepository implements ChatRepository {
  /// Creates the repository. [currentUser] says who "me" is right now.
  MockChatRepository({required this.currentUser}) {
    _add('chat-1', 'user-salma', 'user-farida', 'listing-9', [
      ['user-salma', 'Hi Farida! Is the stand mixer still available?'],
      ['user-farida', 'Yes it is 😊 It works perfectly.'],
      ['user-salma', 'Could we meet in Nasr City on Friday?'],
    ]);
    _add('chat-2', 'user-omar', 'user-farida', null, [
      ['user-omar', 'Loved your crochet post, where do you buy yarn?'],
    ]);
  }

  final String Function() currentUser;

  // chat id -> [user a, user b], listing id, messages
  final Map<String, List<String>> _members = {};
  final Map<String, String?> _listings = {};
  final Map<String, List<Message>> _messages = {};
  final Map<String, DateTime> _lastRead = {}; // "chat|user" -> time
  final _incoming = StreamController<Message>.broadcast();
  var _counter = 0;

  // Adds a sample chat with messages a few minutes apart.
  void _add(String id, String a, String b, String? listing,
      List<List<String>> lines) {
    _members[id] = [a, b];
    _listings[id] = listing;
    final start = DateTime.now().subtract(const Duration(hours: 3));
    _messages[id] = [
      for (var i = 0; i < lines.length; i++)
        Message(
          id: '$id-m$i',
          conversationId: id,
          senderId: lines[i][0],
          body: lines[i][1],
          createdAt: start.add(Duration(minutes: 7 * i)),
        ),
    ];
  }

  @override
  Future<String> openConversation(String otherUserId,
      {String? listingId}) async {
    final me = currentUser();
    if (otherUserId == me) throw Exception('A conversation needs another user');
    for (final id in _members.keys) {
      final pair = _members[id]!;
      if (pair.contains(me) &&
          pair.contains(otherUserId) &&
          _listings[id] == listingId) {
        return id;
      }
    }
    final id = 'chat-new-${_counter++}';
    _members[id] = [me, otherUserId];
    _listings[id] = listingId;
    _messages[id] = [];
    return id;
  }

  @override
  Future<List<Conversation>> getConversations() async {
    final me = currentUser();
    final result = <Conversation>[];
    for (final id in _members.keys) {
      final pair = _members[id]!;
      if (!pair.contains(me)) continue;
      final messages = _messages[id]!;
      final last = messages.isEmpty ? null : messages.last;
      final read = _lastRead['$id|$me'];
      result.add(Conversation(
        id: id,
        otherUserId: pair.firstWhere((u) => u != me),
        listingId: _listings[id],
        lastMessage: last?.body,
        lastMessageAt: last?.createdAt,
        lastIsPhoto: last?.imagePath != null && last!.body.isEmpty,
        isUnread: last != null &&
            last.senderId != me &&
            (read == null || read.isBefore(last.createdAt)),
      ));
    }
    // Newest first; chats with no messages go last.
    result.sort((a, b) {
      final aTime = a.lastMessageAt ?? DateTime(2000);
      final bTime = b.lastMessageAt ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
    return result;
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    return List.of(_messages[conversationId] ?? []);
  }

  @override
  Future<Message> sendMessage(String conversationId, String body) async {
    return _send(conversationId, body.trim(), null);
  }

  @override
  Future<Message> sendPhoto(String conversationId, String filePath) async {
    return _send(conversationId, '', filePath);
  }

  // The mock keeps local file paths, so there is nothing to convert.
  @override
  Future<String> getPhotoLink(String path) async => path;

  // Saves a message and tells the open chats.
  Message _send(String conversationId, String body, String? imagePath) {
    final message = Message(
      id: 'msg-${_counter++}',
      conversationId: conversationId,
      senderId: currentUser(),
      body: body,
      imagePath: imagePath,
      createdAt: DateTime.now(),
    );
    _messages[conversationId]!.add(message);
    _incoming.add(message);
    return message;
  }

  @override
  Stream<Message> watchNewMessages(String conversationId) {
    return _incoming.stream.where((m) => m.conversationId == conversationId);
  }

  @override
  Future<void> markRead(String conversationId) async {
    _lastRead['$conversationId|${currentUser()}'] = DateTime.now();
  }
}
