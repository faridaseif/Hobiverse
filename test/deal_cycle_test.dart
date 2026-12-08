import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/mock_user_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_listings_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_purchases_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_swaps_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show open, pumpApp;

// listing-9 is Farida's stand mixer (for sale). offer-1 is Youssef's
// listing-5 for Farida's listing-4.
String _user = mockFarida;
MockMarketplaceRepository _repository() {
  _user = mockFarida;
  return MockMarketplaceRepository(currentUser: () => _user);
}

/// What "Test as" does.
Future<void> _switchTo(WidgetTester tester, String user) async {
  _user = user;
  ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
      .read(mockUserProvider.notifier)
      .select(user);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fills in the open review sheet and sends it.
Future<void> _review(WidgetTester tester, int stars, String comment) async {
  await _tap(tester, find.byTooltip('$stars stars'));
  await tester.enterText(find.byType(TextField), comment);
  await _tap(tester, find.text('Submit review'));
  expect(find.text('Review sent. Thank you!'), findsOneWidget);
}

void main() {
  testWidgets('Buy Now and Request Item prepare a message', (tester) async {
    final repository = _repository();
    await open(tester, repository, 'listing-1');
    await _tap(tester, find.text('Buy Now'));
    expect(
      find.text("Chat coming soon. Your message: Hi! I'd like to buy your "
          'Canon EOS 700D with 18-55mm lens.'),
      findsOneWidget,
    );

    await pumpApp(tester, repository, const SizedBox());
    await open(tester, repository, 'listing-6');
    await _tap(tester, find.text('Request Item'));
    expect(
      find.text('Chat coming soon. Your message: '
          'Hi! Could I have your Pothos cuttings?'),
      findsOneWidget,
    );
  });

  testWidgets('sold with a buyer, then both sides review once', (tester) async {
    final repository = _repository();
    await open(tester, repository, 'listing-9');

    // Closing the sheet changes nothing.
    await _tap(tester, find.text('Mark as sold'));
    expect(find.text('Who got it?'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    var item = (await repository.getListingById('listing-9'))!;
    expect(item.status, ListingStatus.active);

    await _tap(tester, find.text('Mark as sold'));
    await _tap(tester, find.widgetWithText(ListTile, 'Omar'));
    item = (await repository.getListingById('listing-9'))!;
    expect(item.status, ListingStatus.sold);
    expect(item.buyerId, mockOmar);

    // The seller reviews the buyer.
    await _tap(tester, find.text('Rate Omar'));
    await _review(tester, 4, 'Paid on time');
    expect(find.text('Rate Omar'), findsNothing);
    expect(find.text('Completed'), findsOneWidget);

    // The buyer reviews the seller, and the seller row updates.
    await _switchTo(tester, mockOmar);
    expect(find.text('No reviews yet'), findsOneWidget);
    await _tap(tester, find.text('Rate Farida'));
    await _review(tester, 5, 'Great mixer');
    expect(find.text('Rate Farida'), findsNothing);
    expect(find.text('5.0 (1 review)'), findsOneWidget);

    await _tap(tester, find.text('5.0 (1 review)'));
    expect(find.text('Great mixer'), findsOneWidget);
    expect(find.widgetWithText(CircleAvatar, 'O'), findsOneWidget);

    await expectLater(
      repository.addReview(
        revieweeId: mockFarida,
        listingId: 'listing-9',
        rating: 1,
      ),
      throwsException,
    );
    expect(tester.takeException(), isNull);
  });

  test('the average includes every review, and others cannot review', () async {
    final repository = _repository();
    await repository.completeListing('listing-9', buyerId: mockOmar);
    await repository.completeListing('listing-3', buyerId: mockSalma);

    _user = mockOmar;
    await repository.addReview(
        revieweeId: mockFarida, listingId: 'listing-9', rating: 5);
    _user = mockSalma;
    await repository.addReview(
        revieweeId: mockFarida, listingId: 'listing-3', rating: 2);
    // Salma was not the buyer of the mixer.
    await expectLater(
      repository.addReview(
          revieweeId: mockFarida, listingId: 'listing-9', rating: 1),
      throwsException,
    );

    final reviews = await repository.getReviewsForUser(mockFarida);
    final total = reviews.fold(0, (sum, review) => sum + review.rating);
    expect(total / reviews.length, 3.5);
  });

  testWidgets('My listings offers to rate the buyer', (tester) async {
    final repository = _repository();
    await repository.completeListing('listing-9', buyerId: mockSalma);
    await repository.completeListing('listing-3');
    await pumpApp(tester, repository, const MyListingsScreen());
    await _tap(tester, find.widgetWithText(Tab, 'Completed'));
    // Nobody to rate for the item that went outside Hobiverse.
    expect(find.byType(ActionChip), findsOneWidget);

    await _tap(tester, find.text('Rate Salma'));
    await _review(tester, 5, '');
    expect(find.byType(ActionChip), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('My purchases lists what you got and who to rate',
      (tester) async {
    final repository = _repository();
    await pumpApp(tester, repository, const MyPurchasesScreen());
    expect(find.text('Nothing bought yet'), findsOneWidget);

    // Omar buys the mixer; Youssef and Farida swap games.
    await repository.completeListing('listing-9', buyerId: mockOmar);
    await repository.respondToSwapOffer('offer-1', SwapOfferStatus.accepted);
    await repository.completeSwap('offer-1');

    await pumpApp(tester, repository, const SizedBox());
    await pumpApp(tester, repository, const MyPurchasesScreen());
    expect(find.text('PS4 game: God of War'), findsOneWidget); // swapped for
    expect(find.text('Stand mixer, 5 litre bowl'), findsNothing); // sold
    await _tap(tester, find.text('Rate Youssef'));
    await _review(tester, 5, '');
    expect(find.byType(ActionChip), findsNothing);
    expect(find.text('PS4 game: God of War'), findsOneWidget);

    await _switchTo(tester, mockOmar);
    expect(find.text('Stand mixer, 5 litre bowl'), findsOneWidget);
    expect(find.text('Rate Farida'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a swap completes both listings and is reviewed once',
      (tester) async {
    final repository = _repository();
    await repository.respondToSwapOffer('offer-1', SwapOfferStatus.accepted);
    await pumpApp(tester, repository, const MySwapsScreen());
    expect(find.text('Leave a review'), findsNothing); // not completed yet

    await pumpApp(tester, repository, const SizedBox());
    await open(tester, repository, 'listing-4');
    await _tap(tester, find.text('Mark as swapped'));
    expect(find.text('Who got it?'), findsNothing);
    final mine = (await repository.getListingById('listing-4'))!;
    final theirs = (await repository.getListingById('listing-5'))!;
    expect(mine.status, ListingStatus.sold);
    expect(mine.buyerId, mockYoussef);
    expect(theirs.status, ListingStatus.sold);
    expect(theirs.buyerId, mockFarida);
    expect(find.text('Rate Youssef'), findsOneWidget);

    await pumpApp(tester, repository, const SizedBox());
    await pumpApp(tester, repository, const MySwapsScreen());
    await _tap(tester, find.text('Leave a review'));
    await _review(tester, 5, 'Smooth swap');
    expect(find.text('Leave a review'), findsNothing);

    // The other listing of the swap does not ask a second time.
    await pumpApp(tester, repository, const SizedBox());
    await open(tester, repository, 'listing-5');
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    expect(find.text('Rate Farida'), findsNothing);

    await _switchTo(tester, mockYoussef);
    expect(find.text('Rate Farida'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
