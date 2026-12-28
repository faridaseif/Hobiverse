// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/photo_source_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../marketplace/presentation/providers/photo_picker_provider.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';
import '../providers/chat_providers.dart';
import '../widgets/listing_strip.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';

/// One chat: the other person (and the listing) on top, the messages,
/// and the box to write in. New messages appear live.
class ChatScreen extends ConsumerStatefulWidget {
  /// Creates the screen for one conversation.
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherUserId,
    this.listingId,
  });

  final String conversationId;
  final String otherUserId;
  final String? listingId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  /// Marks the chat as read once the screen is open.
  @override
  void initState() {
    super.initState();
    Future.microtask(_markRead);
  }

  // Marks the chat as read; a failure here doesn't matter to the user.
  Future<void> _markRead() async {
    try {
      await ref
          .read(chatMessagesProvider(widget.conversationId).notifier)
          .markRead();
    } catch (_) {}
  }

  // Sends a message, showing a SnackBar if it fails.
  Future<void> _send(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref
          .read(chatMessagesProvider(widget.conversationId).notifier)
          .send(text);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
      rethrow; // keeps the text in the box
    }
  }

  // Picks a photo and sends it, showing a SnackBar if it fails.
  Future<void> _sendPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final source = await askPhotoSource(context);
    if (source == null || !mounted) return;
    try {
      final picked = await ref.read(photoPickerProvider).pick(source, 1);
      if (picked.isEmpty || !mounted) return;
      await ref
          .read(chatMessagesProvider(widget.conversationId).notifier)
          .sendPhoto(picked.first);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.photoFailed)));
    }
  }

  // The other person's photo and name, with the listing title under it.
  Widget _buildTitle(AppLocalizations l10n) {
    final person = ref.watch(profileByIdProvider(widget.otherUserId)).value;
    final name = person?.displayName ?? l10n.hobiverseUser;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => openMemberPage(context, widget.otherUserId),
      child: Row(
        children: [
          ProfileAvatar(
            url: person?.avatarUrl,
            name: name,
            radius: AppSizes.avatarRadius * 2,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  /// Draws the top bar, the messages and the input.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final me = ref.watch(authProvider);
    final messages = ref.watch(chatMessagesProvider(widget.conversationId));
    final list = messages.value;

    Widget body;
    if (messages.isLoading && list == null) {
      body = const LoadingState();
    } else if (messages.hasError && list == null) {
      body = ErrorState(
        onRetry: () =>
            ref.invalidate(chatMessagesProvider(widget.conversationId)),
      );
    } else if (list == null || list.isEmpty) {
      body =
          EmptyState(icon: Icons.waving_hand_outlined, message: l10n.sayHello);
    } else {
      // reverse: the newest message sits at the bottom, by the input.
      body = ListView.builder(
        reverse: true,
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final message = list[list.length - 1 - i];
          return MessageBubble(
            message: message,
            isMine: message.senderId == me,
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: _buildTitle(l10n)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: Column(
            children: [
              if (widget.listingId != null)
                ListingStrip(listingId: widget.listingId!),
              Expanded(child: body),
              MessageInput(onSend: _send, onPhoto: _sendPhoto),
            ],
          ),
        ),
      ),
    );
  }
}
