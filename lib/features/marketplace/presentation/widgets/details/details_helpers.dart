// Owner: M1. Small helpers shared by the listing details widgets.
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// Sizes used only on the details screen.
abstract class DetailsSizes {
  static const photoFraction = 0.45; // of the screen height
  static const sheetRadius = 28.0;
  static const dot = 8.0;
  static const activeDot = 24.0;
  static const sellerRadius = 24.0;
  static const star = 14.0;
  static const thumbnail = 48.0;
  static const photoButton = 40.0;
  static const categoryIcon = 28.0;
  static const offerSheetHeight = 0.8; // of the screen height
}

/// "Free", "Swap" or the price in the user's language.
String priceText(AppLocalizations l10n, double? price) {
  if (price == null) return l10n.priceSwap;
  if (price == 0) return l10n.priceFree;
  final number = intl.NumberFormat.decimalPattern(l10n.localeName);
  return l10n.priceEgp(number.format(price));
}

/// The name of a condition.
String conditionText(AppLocalizations l10n, ListingCondition condition) {
  switch (condition) {
    case ListingCondition.brandNew:
      return l10n.conditionBrandNew;
    case ListingCondition.likeNew:
      return l10n.conditionLikeNew;
    case ListingCondition.good:
      return l10n.conditionGood;
    case ListingCondition.fair:
      return l10n.conditionFair;
  }
}

/// The name of a listing type.
String typeText(AppLocalizations l10n, ListingType type) {
  switch (type) {
    case ListingType.sell:
      return l10n.typeSell;
    case ListingType.swap:
      return l10n.priceSwap;
    case ListingType.giveaway:
      return l10n.priceFree;
  }
}

/// The grey-brown used for less important text.
Color mutedColor(BuildContext context) {
  return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65);
}

/// The outlined terracotta pill.
ButtonStyle outlinedPillStyle() {
  return OutlinedButton.styleFrom(
    foregroundColor: AppColors.terracotta,
    side: const BorderSide(color: AppColors.terracotta),
    minimumSize: const Size(0, AppSizes.buttonHeight),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    shape: const StadiumBorder(),
  );
}

/// Shows a short message at the bottom of the screen.
void showMessage(ScaffoldMessengerState messenger, String text) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(text)));
}

/// The repository's own message, or a general one.
String errorText(AppLocalizations l10n, Object error) {
  final text = error.toString();
  if (!text.startsWith('Exception: ')) return l10n.somethingWentWrong;
  return text.substring('Exception: '.length);
}
