// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hobiverse';

  @override
  String get tagline => 'Find your hobby. Find your people. Find your stuff.';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get saveItem => 'Save item';

  @override
  String get removeSaved => 'Remove from saved';

  @override
  String get priceFree => 'Free';

  @override
  String get priceSwap => 'Swap';

  @override
  String priceEgp(String price) {
    return 'EGP $price';
  }
}
