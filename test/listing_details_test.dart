import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/saved_listings_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/marketplace_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The app on a small phone, showing [home].
Future<void> pumpApp(
  WidgetTester tester,
  MockMarketplaceRepository repository,
  Widget home, {
  String locale = 'en',
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [marketplaceRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens the details of one mock listing.
Future<void> open(
  WidgetTester tester,
  MockMarketplaceRepository repository,
  String id, {
  String locale = 'en',
}) async {
  final listing = await repository.getListingById(id);
  await pumpApp(
    tester,
    repository,
    ListingDetailsScreen(listing: listing!),
    locale: locale,
  );
}

void main() {
  // listing-1 is a sale, listing-4 is my swap, listing-5 is someone's swap.
  for (final locale in ['en', 'ar']) {
    for (final id in ['listing-1', 'listing-4', 'listing-5']) {
      testWidgets('$id fits a small phone in $locale', (tester) async {
        await open(tester, MockMarketplaceRepository(), id, locale: locale);
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a card flies into the details and back', (tester) async {
    await pumpApp(
      tester,
      MockMarketplaceRepository(),
      const MarketplaceScreen(),
    );
    // The same listing is in "Nearby" and "Fresh", so tags must not clash.
    final title = find.text('LEGO Technic racing car').first;
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ListingDetailsScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only other people get the buyer bar', (tester) async {
    await open(tester, MockMarketplaceRepository(), 'listing-1');
    expect(find.text('Request to buy'), findsOneWidget);
    expect(find.text('Follow'), findsOneWidget);
  });

  testWidgets('"Test as" changes who owns what', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // No override: this uses the app's own provider.
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MarketplaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MarketplaceScreen)),
    );
    final repository = container.read(marketplaceRepositoryProvider);
    await repository.toggleSaved('listing-2');
    expect(repository.currentUserId, 'user-farida');
    expect(find.text('Stand mixer, 5 litre bowl'), findsNothing); // her own

    await tester.tap(find.byTooltip('Test as'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Omar'));
    await tester.pumpAndSettle();

    expect(find.text('Now testing as Omar'), findsOneWidget);
    expect(repository.currentUserId, 'user-omar');
    expect(container.read(marketplaceRepositoryProvider), same(repository));
    expect(find.text('Stand mixer, 5 litre bowl'), findsWidgets);
    // Saved items belong to each user.
    expect(await container.read(savedListingsProvider.future), isEmpty);
  });

  testWidgets('a swap offer can be sent', (tester) async {
    final repository = MockMarketplaceRepository();
    await open(tester, repository, 'listing-5');

    await tester.tap(find.text('Offer a Swap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send offer'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an item to offer first.'), findsOneWidget);

    await tester.tap(find.text('Stand mixer, 5 litre bowl'));
    // Let the SnackBar leave, so it does not cover the button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send offer'));
    await tester.pumpAndSettle();
    expect(find.text('Swap offer sent!'), findsOneWidget);
    final offers = await repository.getOffers();
    expect(offers.where((o) => o.listingId == 'listing-5').length, 1);
  });

  testWidgets('the owner can delete after confirming', (tester) async {
    final repository = MockMarketplaceRepository();
    await open(tester, repository, 'listing-4');
    expect(find.text('Follow'), findsNothing);
    expect(find.text('Offer a Swap'), findsNothing);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await repository.getListingById('listing-4'), isNull);
  });

  testWidgets('the owner can mark a swap as done', (tester) async {
    await open(tester, MockMarketplaceRepository(), 'listing-4');
    await tester.tap(find.text('Mark as swapped'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Someone outside Hobiverse'));
    await tester.pumpAndSettle();
    expect(find.text('Marked as swapped.'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Mark as swapped'), findsNothing);
  });
}
