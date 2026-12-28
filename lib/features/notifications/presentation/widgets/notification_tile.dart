// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chat/presentation/widgets/chat_time.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';
import '../../data/models/app_notification.dart';
import 'notification_text.dart';

/// One notification: who, what, when. Unread ones are bold with a dot.
class NotificationTile extends ConsumerWidget {
  /// Creates the row. [onTap] opens what the notification is about.
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  /// Draws the row.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final actor = ref.watch(profileByIdProvider(notification.actorId)).value;
    final name = actor?.displayName ?? l10n.hobiverseUser;
    final unread = !notification.isRead;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: ProfileAvatar(
          url: actor?.avatarUrl,
          name: name,
          radius: AppSizes.chatAvatarRadius,
        ),
        title: Text(
          notificationText(l10n, notification.type, name),
          style: TextStyle(fontWeight: unread ? FontWeight.bold : null),
        ),
        subtitle: Text(chatTime(notification.createdAt, l10n.localeName)),
        trailing: unread
            ? Badge(
                smallSize: AppSpacing.sm,
                backgroundColor: theme.colorScheme.primary,
              )
            : null,
      ),
    );
  }
}
