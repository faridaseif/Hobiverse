import '../../l10n/app_localizations.dart';

/// Turns an error from a repository into a message in the user's language.
/// The repositories throw short English messages; anything unknown becomes a
/// general "something went wrong".
String localizedError(AppLocalizations l10n, Object error) {
  final text = error.toString().replaceFirst('Exception: ', '');
  switch (text) {
    case 'Wrong email or password':
    case 'Invalid login credentials': // Supabase
      return l10n.errorWrongLogin;
    case 'This email already has an account':
    case 'User already registered': // Supabase
      return l10n.errorEmailUsed;
    case 'Email not confirmed': // Supabase
      return l10n.errorEmailNotConfirmed;
    case 'Too many emails':
      return l10n.errorTooManyEmails;
    case 'This email cannot be used':
      return l10n.errorEmailRefused;
    case 'No connection':
      return l10n.errorNoConnection;
    case 'This username is taken':
      return l10n.errorUsernameTaken;
    case 'Please sign in first':
      return l10n.errorSignInFirst;
    case 'You already have a pending offer on this listing':
      return l10n.errorOfferPending;
    case 'A listing in this offer is no longer available':
    case 'The listing you offered is not available':
    case 'You cannot make an offer on this listing':
    case 'Listing not found':
    case 'Offer not found':
      return l10n.errorListingUnavailable;
    case 'This deal is already completed':
    case 'This deal cannot be changed':
    case 'This offer cannot be changed':
      return l10n.errorDealClosed;
    case 'You already reviewed this deal':
      return l10n.errorAlreadyReviewed;
    case 'You can only review after a deal':
      return l10n.errorReviewAfterDeal;
    case 'This is not your listing':
    case 'You are not allowed to do this':
      return l10n.errorNotAllowed;
    default:
      return l10n.somethingWentWrong;
  }
}
