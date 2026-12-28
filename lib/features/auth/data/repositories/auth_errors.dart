// Owner: M4. Turns Supabase's sign-in errors into the app's own messages.
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_repository.dart';

/// The short message for an [error]; localizedError() translates it.
String authMessage(AuthException error) {
  if (error is AuthRetryableFetchException) return 'No connection';
  switch (error.code) {
    case 'invalid_credentials':
      return 'Wrong email or password';
    case 'email_not_confirmed':
      return 'Email not confirmed';
    case 'user_already_exists':
    case 'email_exists':
      return 'This email already has an account';
    case 'over_email_send_rate_limit':
    case 'over_request_rate_limit':
      return 'Too many emails';
    case 'email_address_not_authorized':
    case 'email_address_invalid':
      return 'This email cannot be used';
    default:
      return error.message;
  }
}

/// What to explain when opening a confirmation link failed with [error], or
/// null when the error has nothing to do with a link.
AuthNotice? noticeForLinkError(Object error) {
  if (error is! AuthException || error is AuthRetryableFetchException) {
    return null;
  }
  // Supabase puts the reason of a refused link in statusCode.
  if (error.statusCode == 'otp_expired' || error.code == 'access_denied') {
    return AuthNotice.linkExpired;
  }
  // From here on the email is confirmed; only signing in failed.
  const signInOnly = [
    'flow_state_not_found',
    'flow_state_expired',
    'bad_code_verifier',
  ];
  if (signInOnly.contains(error.code) ||
      error.message.startsWith('Code verifier')) {
    return AuthNotice.emailConfirmed;
  }
  return null;
}
