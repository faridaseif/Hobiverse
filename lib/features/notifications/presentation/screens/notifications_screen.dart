// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../community/presentation/screens/post_details_screen.dart';
import '../../../events/presentation/screens/event_details_screen.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../marketplace/presentation/screens/marketplace_profile_entry.dart';
import '../../data/models/app_notification.dart';
import '../providers/notifications_providers.dart';
import '../widgets/notification_tile.dart';

/// Your notifications, newest first. Tap one to open what it's about,
/// swipe it away to delete it, or mark them all as read.
class NotificationsScreen extends ConsumerWidget {
  /// Creates the screen.
  const NotificationsScreen({super.key});

  // Marks it read, then opens its target. M2's post and event screens say so
  // themselves when the target was deleted.
  Future<void> _open(
      BuildContext context, WidgetRef ref, AppNotification n) async {
    try {
      await ref.read(notificationsProvider.notifier).markRead(n.id);
    } catch (_) {
      // Opening still works; it will show as unread next time.
    }
    if (!context.mounted) return;
    final entity = n.entityId;
    switch (n.type) {
      case NotificationType.message:
        if (entity == null) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChatScreen(conversationId: entity, otherUserId: n.actorId),
          ),
        );
      case NotificationType.swapOffer:
        openMyOffers(context);
      case NotificationType.review:
        context.go(Routes.profile); // your rating is on your profile
      case NotificationType.comment:
      case NotificationType.like:
        if (entity == null) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PostDetailsScreen(postId: entity)),
        );
      case NotificationType.rsvp:
        if (entity == null) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EventDetailsScreen(eventId: entity),
          ),
        );
      case NotificationType.follow:
        openMemberPage(context, n.actorId);
    }
  }

  // Deletes one after a swipe, showing a message.
  Future<void> _delete(
      BuildContext context, WidgetRef ref, AppNotification n) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationsProvider.notifier).delete(n.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.notificationDeleted)));
    } catch (_) {
      ref.invalidate(notificationsProvider); // puts it back
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  // Marks everything as read.
  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationsProvider.notifier).markAllRead();
    } catch (_) {
      ref.invalidate(notificationsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  /// Draws the top bar and the list, or its loading, empty or error state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notifications = ref.watch(notificationsProvider);
    final list = notifications.value;
    final hasUnread = ref.watch(unreadNotificationsProvider) > 0;

    Widget body;
    if (notifications.isLoading && list == null) {
      body = const LoadingState();
    } else if (notifications.hasError && list == null) {
      body = ErrorState(onRetry: () => ref.invalidate(notificationsProvider));
    } else if (list == null || list.isEmpty) {
      body = EmptyState(
        icon: Icons.notifications_none,
        message: l10n.noNotifications,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(notificationsProvider);
          try {
            await ref.read(notificationsProvider.future);
          } catch (_) {}
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final n = list[i];
            return Dismissible(
              key: ValueKey(n.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => _delete(context, ref, n),
              background: Container(
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Icon(Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error),
              ),
              child: NotificationTile(
                notification: n,
                onTap: () => _open(context, ref, n),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (hasUnread)
            Flexible(
              child: TextButton(
                onPressed: () => _markAll(context, ref),
                child: Text(l10n.markAllRead, textAlign: TextAlign.end),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: body,
        ),
      ),
    );
  }
}
