// Owner: M4.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/data/models/app_notification.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../../core/constants/enums.dart';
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
    // Every new message creates a notification, which arrives live.
    ref.listen(notificationsProvider, (before, now) {
      final old = before?.value;
      if (old != null && _messageCount(now.value) > _messageCount(old)) {
        ref.invalidateSelf();
      }
    });
    return ref.watch(chatRepositoryProvider).getConversations();
  }

  // How many message notifications there are.
  int _messageCount(List<AppNotification>? list) {
    var count = 0;
    for (final n in list ?? <AppNotification>[]) {
      if (n.type == NotificationType.message) count++;
    }
    return count;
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
        repository.watchNewMessages(conversationId).listen(_receive);
    ref.onDispose(subscription.cancel);
    return repository.getMessages(conversationId);
  }

  // Adds a message from Realtime. You are looking at the chat, so a message
  // from the other person is read at once.
  Future<void> _receive(Message message) async {
    _add(message);
    if (message.senderId == ref.read(authProvider)) return;
    try {
      await markRead();
    } catch (_) {
      // It stays unread in the inbox until the chat is opened again.
    }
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

  /// Uploads and sends a photo. Throws when it fails.
  Future<void> sendPhoto(String filePath) async {
    final message = await ref
        .read(chatRepositoryProvider)
        .sendPhoto(conversationId, filePath);
    _add(message);
    ref.invalidate(conversationsProvider);
  }

  /// Marks the chat as read, so the inbox drops the unread dot.
  Future<void> markRead() async {
    await ref.read(chatRepositoryProvider).markRead(conversationId);
    if (ref.mounted) ref.invalidate(conversationsProvider);
  }
}

/// The temporary link of one chat photo, by its storage path.
final chatPhotoLinkProvider = AsyncNotifierProvider.autoDispose
    .family<ChatPhotoLinkNotifier, String, String>(
  ChatPhotoLinkNotifier.new,
  retry: (count, error) => null,
);

/// Asks for the link once, while the photo is on screen.
class ChatPhotoLinkNotifier extends AsyncNotifier<String> {
  /// Remembers which photo to load.
  ChatPhotoLinkNotifier(this.path);

  final String path;

  /// Loads the link.
  @override
  Future<String> build() {
    return ref.watch(chatRepositoryProvider).getPhotoLink(path);
  }
}
