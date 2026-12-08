// Owner: M1. The marketplace screens that belong in the profile menu.
//
// How M4 adds them, in the profile screen:
//
//   import '../../../marketplace/presentation/screens/marketplace_profile_entry.dart';
//
//   ListTile(
//     leading: const Icon(Icons.sell_outlined),
//     title: Text(AppLocalizations.of(context)!.myListings),
//     onTap: () => openMyListings(context),
//   ),
//
// Do the same with openSavedListings (l10n.savedTitle), openMyOffers
// (l10n.myOffers) and openMyPurchases (l10n.myPurchases). Then delete the three-dots menu marked
// "DEV ONLY: move to profile" in marketplace_top_bar.dart.
import 'package:material_ui/material_ui.dart';

import 'my_listings_screen.dart';
import 'my_purchases_screen.dart';
import 'my_offers_screen.dart';
import 'saved_listings_screen.dart';

/// Opens your own listings.
void openMyListings(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MyListingsScreen()),
  );
}

/// Opens the listings you saved.
void openSavedListings(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SavedListingsScreen()),
  );
}

/// Opens the offers you received and sent.
void openMyOffers(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MyOffersScreen()),
  );
}

/// Opens the items you got from other people.
void openMyPurchases(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MyPurchasesScreen()),
  );
}
