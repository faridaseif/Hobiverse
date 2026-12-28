// Owner: M4.
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// A small round badge that shows what happened: a heart, a comment, a swap…
class NotificationIcon extends StatelessWidget {
  /// Creates the badge for [type].
  const NotificationIcon({super.key, required this.type});

  final NotificationType type;

  /// Picks the icon and its color.
  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    switch (type) {
      case NotificationType.message:
        icon = Icons.chat_bubble_rounded;
        color = AppColors.denim;
      case NotificationType.swapOffer:
        icon = Icons.swap_horiz_rounded;
        color = AppColors.terracottaDark;
      case NotificationType.comment:
        icon = Icons.forum_rounded;
        color = AppColors.teal;
      case NotificationType.like:
        icon = Icons.favorite_rounded;
        color = AppColors.brick;
      case NotificationType.follow:
        icon = Icons.person_add_rounded;
        color = AppColors.sage;
      case NotificationType.rsvp:
        icon = Icons.confirmation_number_rounded;
        color = AppColors.plum;
      case NotificationType.review:
        icon = Icons.star_rounded;
        color = AppColors.olive;
      case NotificationType.eventReminder:
        icon = Icons.alarm_rounded;
        color = AppColors.plum;
    }
    return CircleAvatar(
      radius: AppSizes.avatarRadius,
      backgroundColor: color,
      foregroundColor: AppColors.white,
      child: Icon(icon, size: AppSizes.badgeIcon),
    );
  }
}
