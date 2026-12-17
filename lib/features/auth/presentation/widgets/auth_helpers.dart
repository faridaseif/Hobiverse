// Owner: M4. Small helpers shared by the login and sign-up screens.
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

/// The repository's own message, or a general one.
String authErrorText(AppLocalizations l10n, Object error) {
  final text = error.toString();
  if (!text.startsWith('Exception: ')) return l10n.somethingWentWrong;
  return text.substring('Exception: '.length);
}
