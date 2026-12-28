// Owner: M4.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/router/routes.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../community/presentation/screens/post_details_screen.dart';
import '../../../events/presentation/screens/event_details_screen.dart';
import '../../../marketplace/presentation/screens/marketplace_profile_entry.dart';
import '../../data/models/app_notification.dart';

/// Opens what a notification is about, from the list or from a push. The post
/// and event screens say so themselves when the target was deleted.
void openNotification(BuildContext context, AppNotification n) {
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
    case NotificationType.eventReminder:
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
