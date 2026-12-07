// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'هوبيفيرس';

  @override
  String get tagline => 'لاقي هوايتك. لاقي ناسك. لاقي حاجتك.';

  @override
  String get somethingWentWrong => 'حصلت مشكلة.';

  @override
  String get tryAgain => 'حاول تاني';

  @override
  String get saveItem => 'احفظ';

  @override
  String get removeSaved => 'شيل من المحفوظات';

  @override
  String get priceFree => 'ببلاش';

  @override
  String get priceSwap => 'تبديل';

  @override
  String priceEgp(String price) {
    return '$price ج.م';
  }
}
