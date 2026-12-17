// Owner: M2.
import '../../../../l10n/app_localizations.dart';
import '../../data/models/community_exception.dart';

/// The message to show in a SnackBar when a community action fails.
String communityErrorMessage(AppLocalizations l10n, Object error) {
  if (error is CommunityException) {
    switch (error.error) {
      case CommunityError.notSignedIn:
        return l10n.communitySignInNeeded;
      case CommunityError.notFound:
        return l10n.communityNotFound;
      case CommunityError.notOwner:
      case CommunityError.notQuestion:
      case CommunityError.selfFollow:
        return l10n.communityNotAllowed;
      case CommunityError.invalidText:
        return l10n.communityTextRequired;
      case CommunityError.invalidReply:
        return l10n.communityInvalidReply;
      case CommunityError.alreadyReported:
        return l10n.communityReportAlreadySent;
    }
  }
  return l10n.somethingWentWrong;
}
