// Owner: M4. Small helpers shared by the login and sign-up screens.
import '../../../../core/utils/error_text.dart';
import '../../../../l10n/app_localizations.dart';

/// Checks that the text looks like an email address.
String? validateEmail(AppLocalizations l10n, String? value) {
  final email = (value ?? '').trim();
  final looksValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return looksValid ? null : l10n.enterValidEmail;
}

/// Checks that the password has at least 6 characters (Supabase's minimum).
String? validatePassword(AppLocalizations l10n, String? value) {
  return (value ?? '').length >= 6 ? null : l10n.passwordTooShort;
}

/// Whether signing in failed because the email is not confirmed yet.
bool isEmailNotConfirmed(Object error) =>
    error.toString().contains('Email not confirmed');

/// The error as a message in the user's language.
String authErrorText(AppLocalizations l10n, Object error) =>
    localizedError(l10n, error);
