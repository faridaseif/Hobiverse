// Owner: M2. Turns event values into text in the app's language.
import 'package:intl/intl.dart' as intl;

import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../data/models/event.dart';
import '../../data/models/event_exception.dart';

/// "Free" or "EGP 350", with the digits of the app's language.
String eventPriceText(AppLocalizations l10n, double price) {
  if (price == 0) return l10n.priceFree;
  final number = intl.NumberFormat.decimalPattern(l10n.localeName);
  return l10n.priceEgp(number.format(price));
}

/// "You're going", "Full", "3 spots left" or "5 going".
String eventStatusText(AppLocalizations l10n, Event event) {
  if (event.isGoing) return l10n.eventYouAreGoing;
  if (event.isFull) return l10n.eventFull;
  final left = event.spotsLeft;
  return left == null
      ? l10n.eventGoingCount(event.goingCount)
      : l10n.eventSpotsLeft(left);
}

/// The day and time, for example "Sat, Dec 19 6:00 PM – 8:00 PM".
String eventDateText(AppLocalizations l10n, DateTime start, DateTime? end) {
  final day = intl.DateFormat.MMMEd(l10n.localeName).add_jm().format(start);
  if (end == null) return day;
  final endText = intl.DateFormat.jm(l10n.localeName).format(end);
  return l10n.eventTimeRange(day, endText);
}

/// A hobby's name from the hobby list, or '' while it is loading.
String hobbyName(List<HobbyOption> hobbies, String id, bool isArabic) {
  for (final hobby in hobbies) {
    if (hobby.id == id) return isArabic ? hobby.nameAr : hobby.nameEn;
  }
  return '';
}

/// A governorate's name from the list, or '' while it is loading.
String governorateName(List<GovernorateOption> places, int id, bool isArabic) {
  for (final place in places) {
    if (place.id == id) return isArabic ? place.nameAr : place.nameEn;
  }
  return '';
}

/// The message to show in a SnackBar when an event action fails.
String eventErrorMessage(AppLocalizations l10n, Object error) {
  if (error is EventException) {
    switch (error.error) {
      case EventError.notSignedIn:
        return l10n.communitySignInNeeded;
      case EventError.notFound:
        return l10n.eventNotFound;
      case EventError.notOwner:
        return l10n.communityNotAllowed;
      case EventError.full:
        return l10n.eventFullError;
      case EventError.invalid:
        return l10n.eventInvalid;
    }
  }
  return l10n.somethingWentWrong;
}
