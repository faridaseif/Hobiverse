import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/widgets/theme_toggle_button.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_listings_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/saved_listings_screen.dart';
import 'package:hobiverse/features/profile/presentation/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show pumpApp;

void main() {
  testWidgets('the theme button swaps moon and sun', (tester) async {
    await pumpApp(
      tester,
      MockMarketplaceRepository(),
      const Scaffold(body: ThemeToggleButton()),
    );
    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode), findsOneWidget);
  });

  testWidgets('the profile opens my listings in owner view', (tester) async {
    await pumpApp(
      tester,
      MockMarketplaceRepository(),
      const ProfileScreen(),
    );
    await tester.scrollUntilVisible(
      find.text('My listings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My listings'));
    await tester.pumpAndSettle();
    expect(find.byType(MyListingsScreen), findsOneWidget);

    await tester.tap(find.text('Stand mixer, 5 litre bowl'));
    await tester.pumpAndSettle();
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    expect(find.text('Your listing'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Finishing the deal moves it to the Completed tab.
    await tester.tap(find.text('Mark as sold'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Someone outside Hobiverse'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Stand mixer, 5 litre bowl'), findsNothing);
    await tester.tap(find.widgetWithText(Tab, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Stand mixer, 5 litre bowl'), findsOneWidget);
  });

  testWidgets('swiping unsaves and Undo brings it back', (tester) async {
    final repository = MockMarketplaceRepository();
    await pumpApp(tester, repository, const SavedListingsScreen());

    await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect((await repository.getSavedListings()).length, 1);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await repository.getSavedListings()).length, 2);
    expect(find.byType(Dismissible), findsNWidgets(2));
  });
}
