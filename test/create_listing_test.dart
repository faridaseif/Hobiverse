import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/marketplace/data/models/listing_image.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/photo_picker_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/create_listing_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// Pretends the user picked one photo.
class FakePicker extends PhotoPicker {
  @override
  Future<List<String>> pick(ImageSource source, int room) async =>
      ['fake/photo.jpg'];
}

/// Fails the first upload, like a lost connection.
class FlakyRepository extends MockMarketplaceRepository {
  bool failed = false;

  @override
  Future<ListingImage> uploadListingImage(String listingId, String filePath) {
    if (!failed) {
      failed = true;
      throw Exception('No connection');
    }
    return super.uploadListingImage(listingId, filePath);
  }
}

/// Opens the form on top of a blank page, on a small phone.
Future<void> openForm(
  WidgetTester tester,
  MockMarketplaceRepository repository, {
  String? editId,
  String locale = 'en',
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final listing =
      editId == null ? null : await repository.getListingById(editId);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        marketplaceRepositoryProvider.overrideWithValue(repository),
        photoPickerProvider.overrideWithValue(FakePicker()),
      ],
      child: MaterialApp(
        theme: theme,
        locale: Locale(locale),
        localizationsDelegates: appDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    ),
  );
  tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute(
          builder: (_) => CreateListingScreen(listing: listing),
        ),
      );
  await tester.pumpAndSettle();
}

/// Scrolls to a widget and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Types into one of the text fields.
Future<void> type(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pumpAndSettle();
}

/// Adds the fake photo through the Camera / Gallery sheet.
Future<void> addPhoto(WidgetTester tester) async {
  await tapOn(tester, find.text('Add photos'));
  await tapOn(tester, find.text('Gallery'));
}

/// Fills everything that every type needs, except the photo.
Future<void> fillBasics(WidgetTester tester) async {
  await type(tester, 'titleField', 'Wooden chess set');
  await tapOn(tester, find.text('Art'));
  await tapOn(tester, find.text('Good'));
}

/// How many listings the user has.
Future<int> mine(MockMarketplaceRepository repository) async =>
    (await repository.getMyListings()).length;

void main() {
  testWidgets('a photo is required', (tester) async {
    final repository = MockMarketplaceRepository();
    final before = await mine(repository);
    await openForm(tester, repository);
    await fillBasics(tester);
    await type(tester, 'priceField', '250');

    await tapOn(tester, find.text('Publish listing'));
    expect(find.text('Add at least one photo'), findsOneWidget);
    // The page scrolled back up to the error.
    expect(
      tester.getTopLeft(find.text('Add at least one photo')).dy,
      inInclusiveRange(0, 720),
    );
    expect(await mine(repository), before);
  });

  testWidgets('a sale needs a price above 0', (tester) async {
    final repository = MockMarketplaceRepository();
    final before = await mine(repository);
    await openForm(tester, repository);
    await addPhoto(tester);
    await fillBasics(tester);

    await tapOn(tester, find.text('Publish listing'));
    expect(find.text('Enter a price above 0'), findsOneWidget);
    await type(tester, 'priceField', '0');
    await tapOn(tester, find.text('Publish listing'));
    expect(find.text('Enter a price above 0'), findsOneWidget);
    expect(await mine(repository), before);
  });

  testWidgets('a swap needs "trade for"', (tester) async {
    final repository = MockMarketplaceRepository();
    final before = await mine(repository);
    await openForm(tester, repository);
    await addPhoto(tester);
    await tapOn(tester, find.text('Swap'));
    await fillBasics(tester);
    expect(find.byKey(const Key('priceField')), findsNothing);

    await tapOn(tester, find.text('Publish listing'));
    expect(find.text('Say what you want in return'), findsOneWidget);
    expect(await mine(repository), before);
  });

  testWidgets('an empty form shows every error', (tester) async {
    await openForm(tester, MockMarketplaceRepository());
    await tapOn(tester, find.text('Publish listing'));
    expect(find.text('Add at least one photo'), findsOneWidget);
    expect(find.text('Use 5 to 60 characters'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('Choose the condition'), findsOneWidget);
  });

  testWidgets('publishing opens the new listing as its owner', (tester) async {
    final repository = MockMarketplaceRepository();
    final before = await mine(repository);
    await openForm(tester, repository);
    await addPhoto(tester);
    expect(find.text('Cover'), findsOneWidget);
    await fillBasics(tester);
    await type(tester, 'priceField', '٢٥٠'); // Arabic digits work too

    await tapOn(tester, find.text('Publish listing'));
    expect(find.text('Your listing is live!'), findsOneWidget);
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    expect(find.byType(CreateListingScreen), findsNothing);
    expect(find.text('Edit'), findsOneWidget);

    final listings = await repository.getMyListings();
    expect(listings.length, before + 1);
    expect(listings.first.title, 'Wooden chess set');
    expect(listings.first.price, 250);
    expect(listings.first.condition, ListingCondition.good);
    expect(listings.first.images.single.path, 'fake/photo.jpg');
  });

  testWidgets('after an error, trying again makes one listing', (tester) async {
    final repository = FlakyRepository();
    final before = await mine(repository);
    await openForm(tester, repository);
    await addPhoto(tester);
    await fillBasics(tester);
    await type(tester, 'priceField', '250');

    await tapOn(tester, find.text('Publish listing'));
    expect(find.textContaining('No connection.'), findsOneWidget);
    expect(find.text('Wooden chess set'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Publish listing'));
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    expect(await mine(repository), before + 1);
    expect((await repository.getMyListings()).first.images.length, 1);
  });

  testWidgets('editing is prefilled and saves the changes', (tester) async {
    final repository = MockMarketplaceRepository();
    final old = (await repository.getListingById('listing-4'))!; // my swap
    await openForm(tester, repository, editId: old.id);
    expect(find.text('Edit listing'), findsOneWidget);
    expect(find.text(old.title), findsOneWidget);
    expect(find.text(old.swapFor!), findsOneWidget);

    // Replace any old photos with a new one.
    for (var i = 0; i < old.images.length; i++) {
      await tapOn(tester, find.byTooltip('Remove photo').first);
    }
    await addPhoto(tester);
    await type(tester, 'titleField', 'A new title');
    await tapOn(tester, find.text('Save changes'));

    final saved = (await repository.getListingById(old.id))!;
    expect(saved.title, 'A new title');
    expect(saved.swapFor, old.swapFor);
    expect(saved.hobbyId, old.hobbyId);
    expect(saved.images.single.path, 'fake/photo.jpg');
    expect(find.byType(CreateListingScreen), findsNothing);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    await openForm(tester, MockMarketplaceRepository());
    await type(tester, 'titleField', 'Half typed');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Save as a draft?'), findsOneWidget);

    await tapOn(tester, find.text('Cancel'));
    expect(find.text('Half typed'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Discard'));
    expect(find.byType(CreateListingScreen), findsNothing);
  });

  testWidgets('leaving with changes to a published listing asks first',
      (tester) async {
    await openForm(tester, MockMarketplaceRepository(), editId: 'listing-4');
    await type(tester, 'titleField', 'Half typed');
    expect(find.text('Save draft'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tapOn(tester, find.text('Discard'));
    expect(find.byType(CreateListingScreen), findsNothing);
  });

  testWidgets('leaving an untouched form does not ask', (tester) async {
    await openForm(tester, MockMarketplaceRepository(), editId: 'listing-4');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(CreateListingScreen), findsNothing);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('fits a small dark phone in $locale', (tester) async {
      await openForm(
        tester,
        MockMarketplaceRepository(),
        locale: locale,
        theme: AppTheme.dark,
      );
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
