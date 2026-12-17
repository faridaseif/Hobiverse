// Owner: M2.
import '../../../../l10n/app_localizations.dart';
import '../../data/models/community_exception.dart';

/// The message to show in a SnackBar when a community action fails.
String communityErrorMessage(AppLocalizations l10n, Object error) {
  if (error is CommunityException) {
    if (error.error == CommunityError.notSignedIn) {
      return l10n.communitySignInNeeded;
    }
    if (error.error == CommunityError.notFound) return l10n.communityNotFound;
  }
  return l10n.somethingWentWrong;
}
