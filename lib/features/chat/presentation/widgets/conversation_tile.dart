// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../marketplace/presentation/providers/listing_details_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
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

  // The person, with the item you talk about stuck on the corner.
  Widget _buildPicture(WidgetRef ref, String? avatarUrl, String name) {
    final avatar = ProfileAvatar(
      url: avatarUrl,
      name: name,
      radius: AppSizes.chatAvatarRadius,
    );
    final id = conversation.listingId;
    if (id == null) return avatar;
    final item = ref.watch(listingDetailsProvider(id)).value;
    if (item == null || item.images.isEmpty) return avatar;
    return SizedBox.square(
      dimension: AppSizes.chatAvatarRadius * 2 + AppSpacing.sm,
      child: Stack(
        children: [
          avatar,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox.square(
                dimension: AppSizes.chatAvatarRadius,
                child: HobbyImage(
                  path: ref
                      .read(marketplaceRepositoryProvider)
                      .getImageUrl(item.images.first.path),
                  hobbySlug: '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

    // Unread chats stand out as cards; the rest sit on the page.
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: conversation.isUnread
          ? null
          : theme.colorScheme.surface.withValues(alpha: 0),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: _buildPicture(ref, person?.avatarUrl, name),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: bold),
        ),
        subtitle: Text(
          conversation.lastIsPhoto
              ? l10n.chatPhoto
              : conversation.lastMessage ?? l10n.noMessagesInChat,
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
