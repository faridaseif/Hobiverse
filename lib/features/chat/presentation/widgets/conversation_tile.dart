// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';
import '../../data/models/conversation.dart';
import '../screens/chat_screen.dart';
import 'chat_time.dart';

/// One row of the inbox: photo, name, last message, time and unread dot.
class ConversationTile extends ConsumerWidget {
  /// Creates the row for [conversation].
  const ConversationTile({super.key, required this.conversation});

  final Conversation conversation;

  /// Draws the row; tapping it opens the chat.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final person =
        ref.watch(profileByIdProvider(conversation.otherUserId)).value;
    final name = person?.displayName ?? l10n.hobiverseUser;
    final time = conversation.lastMessageAt;
    final bold = conversation.isUnread ? FontWeight.bold : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: ProfileAvatar(
          url: person?.avatarUrl,
          name: name,
          radius: AppSizes.chatAvatarRadius,
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: bold),
        ),
        subtitle: Text(
          conversation.lastMessage ?? l10n.noMessagesInChat,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: bold),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (time != null)
              Text(chatTime(time, l10n.localeName),
                  style: theme.textTheme.bodySmall),
            if (conversation.isUnread) ...[
              const SizedBox(height: AppSpacing.xs),
              Badge(
                smallSize: AppSpacing.sm,
                backgroundColor: theme.colorScheme.primary,
              ),
            ],
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              conversationId: conversation.id,
              otherUserId: conversation.otherUserId,
              listingId: conversation.listingId,
            ),
          ),
        ),
      ),
    );
  }
}
