import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/widgets/listing_card.dart';
import 'package:hobiverse/features/marketplace/data/models/listing.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/marketplace_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/widgets/listing_grid.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// A mock whose listings can be made to fail.
class FailingRepository extends MockMarketplaceRepository {
  bool fail = true;

  @override
  Future<List<Listing>> getListings({
    List<String>? hobbyIds,
    double? maxPrice,
    ListingType? type,
    int? governorateId,
    String? searchText,
    String? sellerId,
    int limit = 20,
    int offset = 0,
  }) {
    if (fail) throw Exception('offline');
    return super.getListings(searchText: searchText);
  }
}

Widget app(MockMarketplaceRepository repository, {Locale? locale}) {
  return ProviderScope(
    overrides: [marketplaceRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: appDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MarketplaceScreen(),
    ),
  );
}

void main() {
  testWidgets('empty search can be cleared', (tester) async {
    await tester.pumpWidget(app(MockMarketplaceRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('No items match your search.'), findsOneWidget);

    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.byType(ListingGrid), findsOneWidget);
    expect(find.text('zzzz'), findsNothing);
  });

  testWidgets('error state can be retried', (tester) async {
    final repository = FailingRepository();
    await tester.pumpWidget(app(repository));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);

    repository.fail = false;
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(ListingGrid), findsOneWidget);
  });

  testWidgets('tapping a card opens its details', (tester) async {
    await tester.pumpWidget(app(MockMarketplaceRepository()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(ListingCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListingCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('fits a small phone in $locale', (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        app(MockMarketplaceRepository(), locale: Locale(locale)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.byIcon(Icons.view_list));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.view_list));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the last card scrolls above the add button', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(MockMarketplaceRepository()));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -10000),
    );
    await tester.pumpAndSettle();

    final lastCard = tester.getRect(find.byType(ListingCard).last);
    final button = tester.getRect(find.byType(FloatingActionButton));
    expect(lastCard.bottom, lessThanOrEqualTo(button.top));
  });
}
