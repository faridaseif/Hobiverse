// Owner: M4.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/conversation.dart';
import '../../data/models/message.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/mock_chat_repository.dart';
import '../../data/repositories/supabase_chat_repository.dart';

/// The chat repository: mock in mock mode, else Supabase.
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  if (useMockData) {
    // read, not watch: switching users must keep the same fake chats.
    return MockChatRepository(currentUser: () => ref.read(authProvider) ?? '');
  }
  return SupabaseChatRepository(ref.watch(supabaseProvider));
});

/// Your chats for the Messages tab, newest first.
final conversationsProvider =
    AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>(
  ConversationsNotifier.new,
);

/// Loads your chats again when another user signs in.
class ConversationsNotifier extends AsyncNotifier<List<Conversation>> {
  /// Loads the chats.
  @override
  Future<List<Conversation>> build() {
    ref.watch(authProvider);
    return ref.watch(chatRepositoryProvider).getConversations();
  }
}

/// The messages of one chat, kept live while the chat is open.
final chatMessagesProvider = AsyncNotifierProvider.autoDispose
    .family<ChatMessagesNotifier, List<Message>, String>(
  ChatMessagesNotifier.new,
  retry: (count, error) => null,
);

/// Loads a chat's messages, then adds each new one as it arrives.
class ChatMessagesNotifier extends AsyncNotifier<List<Message>> {
  /// Remembers which chat to load.
  ChatMessagesNotifier(this.conversationId);

  final String conversationId;

  /// Loads the messages and starts listening for new ones.
  @override
  Future<List<Message>> build() async {
    final repository = ref.watch(chatRepositoryProvider);
    final subscription =
        repository.watchNewMessages(conversationId).listen(_add);
    ref.onDispose(subscription.cancel);
    return repository.getMessages(conversationId);
  }

  // Adds a message unless it is already there (your own message comes
  // back from Realtime too).
  void _add(Message message) {
    final current = state.value ?? [];
    if (current.any((m) => m.id == message.id)) return;
    state = AsyncData([...current, message]);
  }

  /// Sends a message. Throws an Exception with a message when it fails.
  Future<void> send(String body) async {
    final message = await ref
        .read(chatRepositoryProvider)
        .sendMessage(conversationId, body);
    _add(message);
    ref.invalidate(conversationsProvider); // new preview line in the inbox
  }

  /// Marks the chat as read, so the inbox drops the unread dot.
  Future<void> markRead() async {
    await ref.read(chatRepositoryProvider).markRead(conversationId);
    ref.invalidate(conversationsProvider);
  }
}
