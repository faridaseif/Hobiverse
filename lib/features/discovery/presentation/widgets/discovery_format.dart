// Owner: M3.
import 'package:intl/intl.dart' as intl;

import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby_guide.dart';

/// "EGP 1,500" in the user's language.
String formatEgp(AppLocalizations l10n, double amount) {
  final number = intl.NumberFormat.decimalPattern(l10n.localeName);
  return l10n.priceEgp(number.format(amount.round()));
}

/// "EGP 900 – EGP 1,600": the guide's cheapest and full starting cost.
String costRangeText(AppLocalizations l10n, HobbyGuide guide) {
  return l10n.costRange(
    formatEgp(l10n, guide.minCost),
    formatEgp(l10n, guide.maxCost),
  );
}

/// "Easy", "Medium" or "Hard".
String difficultyText(AppLocalizations l10n, int difficulty) {
  if (difficulty <= 1) return l10n.difficultyEasy;
  if (difficulty == 2) return l10n.difficultyMedium;
  return l10n.difficultyHard;
}
