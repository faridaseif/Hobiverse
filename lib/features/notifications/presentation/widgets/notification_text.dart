// Owner: M4.
import '../../../../core/constants/enums.dart';
import '../../../../l10n/app_localizations.dart';

/// The sentence for a notification, like "Salma sent you a message".
String notificationText(
    AppLocalizations l10n, NotificationType type, String name) {
  switch (type) {
    case NotificationType.message:
      return l10n.notifMessage(name);
    case NotificationType.swapOffer:
      return l10n.notifOffer(name);
    case NotificationType.comment:
      return l10n.notifComment(name);
    case NotificationType.like:
      return l10n.notifLike(name);
    case NotificationType.follow:
      return l10n.notifFollow(name);
    case NotificationType.rsvp:
      return l10n.notifRsvp(name);
    case NotificationType.review:
      return l10n.notifReview(name);
    case NotificationType.eventReminder:
      return l10n.notifEventReminder(name);
  }
}
