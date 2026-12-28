import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The translations used by the app and by every widget test: our own texts
/// plus Flutter's (dates, tooltips, text direction). Use this list and not
/// `AppLocalizations.localizationsDelegates`: that one is generated, and some
/// Flutter versions generate it without the material_ui translations.
const List<LocalizationsDelegate<dynamic>> appDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
