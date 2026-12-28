// Owner: M4.
import '../../../../l10n/app_localizations.dart';
import '../../data/services/location_service.dart';

/// What to tell someone whose location couldn't be read.
String locationErrorText(AppLocalizations l10n, Object error) {
  if (error is LocationOffException) return l10n.locationOff;
  if (error is LocationDeniedException) return l10n.locationDenied;
  return l10n.locationNotFound;
}
