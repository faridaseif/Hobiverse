import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_preferences.dart';
import 'core/widgets/session_scope.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  // A confirmation link opens the app with ?code=..., which Supabase turns into
  // a session here and then removes from the address.
  final fromEmailLink = Uri.base.queryParameters.containsKey('code');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_PUBLISHABLE_KEY']!,
  );
  // Dates use the same digits as prices and counts (1, 2, 3) in Arabic too.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  final preferences = await SharedPreferences.getInstance();
  // Only a link that worked is removed; a reload with an old one says nothing.
  final confirmed = fromEmailLink &&
      !Uri.base.queryParameters.containsKey('code') &&
      Supabase.instance.client.auth.currentUser != null;
  runApp(
    SessionScope(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const HobiverseApp(),
    ),
  );
  if (confirmed) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _welcome());
  }
}

/// Says that the email is confirmed, after signing in through the link.
void _welcome() {
  final messenger = messengerKey.currentState;
  if (messenger == null) return;
  final l10n = AppLocalizations.of(messenger.context)!;
  messenger.showSnackBar(SnackBar(content: Text(l10n.emailConfirmedWelcome)));
}
