import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/chat/presentation/screens/chat_screen.dart';
import 'package:hobiverse/features/marketplace/data/models/offer.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_offers_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show open, pumpApp;

// listing-9 is Farida's stand mixer (for sale), listing-3 her free yarn.
String _user = mockFarida;
MockMarketplaceRepository _repository(String user) {
  _user = user;
  return MockMarketplaceRepository(currentUser: () => _user);
}

/// What "Test as" does.
Future<void> _switchTo(WidgetTester tester, String user) async {
  _user = user;
  ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
      .read(authProvider.notifier)
      .testAs(user);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The offer [user] made on a listing.
Future<Offer> _offerOf(
    MockMarketplaceRepository repository, String user, String listing) async {
  final before = _user;
  _user = user;
  final offers = await repository.getOffers();
  _user = before;
  return offers
      .firstWhere((o) => o.offererId == user && o.listingId == listing);
}

void main() {
  testWidgets('send, accept (declining the others), complete and review',
      (tester) async {
    // Salma asks first.
    final repository = _repository(mockSalma);
    await repository.sendOffer(listingId: 'listing-9', type: OfferType.buy);

    // Omar asks through the sheet.
    _user = mockOmar;
    await open(tester, repository, 'listing-9');
    await _tap(tester, find.text('Request to buy'));
    expect(find.text('EGP 2,300'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Friday in Maadi?');
    await _tap(tester, find.text('Send request'));
    expect(find.text('Your request was sent to the owner.'), findsOneWidget);
    // The button now says so and cannot be used again.
    final sent = find.widgetWithText(ElevatedButton, 'Request sent');
    expect(tester.widget<ElevatedButton>(sent).onPressed, isNull);

    // Farida accepts Omar's request in My offers.
    _user = mockFarida;
    await tester.pumpWidget(const SizedBox()); // a fresh app
    await pumpApp(tester, repository, const MyOffersScreen());
    expect(find.text('Buy'), findsNWidgets(2));
    expect(find.text('EGP 2,300'), findsNWidgets(2));
    expect(find.text('Friday in Maadi?'), findsOneWidget);
    // Omar's request is the newest, so it comes first.
    await _tap(tester, find.text('Accept').first);
    expect(find.text('Accept this request?'), findsOneWidget);
    await _tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Accept')));

    var item = (await repository.getListingById('listing-9'))!;
    expect(item.status, ListingStatus.reserved);
    expect(item.buyerId, mockOmar);
    expect((await _offerOf(repository, mockOmar, 'listing-9')).status,
        OfferStatus.accepted);
    expect((await _offerOf(repository, mockSalma, 'listing-9')).status,
        OfferStatus.declined);
    await _tap(tester, find.text('Message'));
    expect(find.byType(ChatScreen), findsOneWidget);

    // Marking it sold does not ask who got it.
    await tester.pumpWidget(const SizedBox()); // a fresh app
    await open(tester, repository, 'listing-9');
    await _tap(tester, find.text('Mark as sold'));
    expect(find.text('Who got it?'), findsNothing);
    item = (await repository.getListingById('listing-9'))!;
    expect(item.status, ListingStatus.sold);
    expect(item.buyerId, mockOmar);

    // Both sides review.
    await _tap(tester, find.text('Rate Omar Khaled'));
    await _tap(tester, find.byTooltip('5 stars'));
    await _tap(tester, find.text('Submit review'));
    expect(find.text('Rate Omar Khaled'), findsNothing);
    await _switchTo(tester, mockOmar);
    await _tap(tester, find.text('Rate Farida Seif'));
    await _tap(tester, find.byTooltip('4 stars'));
    await _tap(tester, find.text('Submit review'));
    expect(find.text('4.0 (1 review)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a free item is requested, accepted and given away',
      (tester) async {
    final repository = _repository(mockNour);
    await open(tester, repository, 'listing-3');
    await _tap(tester, find.text('Request item'));
    await _tap(tester, find.text('Send request')); // no message needed
    final offer = await _offerOf(repository, mockNour, 'listing-3');
    expect(offer.type, OfferType.free);
    expect(offer.message, isNull);

    _user = mockFarida;
    await repository.respondToOffer(offer.id, OfferStatus.accepted);
    // Only the seller completes a giveaway.
    _user = mockNour;
    await expectLater(repository.completeOffer(offer.id), throwsException);
    // No review before it is completed.
    await expectLater(
      repository.addReview(
          revieweeId: mockFarida, listingId: 'listing-3', rating: 5),
      throwsException,
    );

    _user = mockFarida;
    await tester.pumpWidget(const SizedBox()); // a fresh app
    await open(tester, repository, 'listing-3');
    await _tap(tester, find.text('Mark as given away'));
    expect(find.text('Marked as given away.'), findsOneWidget);
    expect(find.text('Rate Nour Hassan'), findsOneWidget);
  });

  test('a request must fit the listing', () async {
    final repository = _repository(mockOmar);
    await expectLater(
      repository.sendOffer(listingId: 'listing-9', type: OfferType.free),
      throwsException,
    );
    await expectLater(
      repository.sendOffer(
          listingId: 'listing-9',
          type: OfferType.buy,
          offeredListingId: 'listing-2'),
      throwsException,
    );
    await repository.sendOffer(listingId: 'listing-9', type: OfferType.buy);
    await expectLater(
      repository.sendOffer(listingId: 'listing-9', type: OfferType.buy),
      throwsException,
    );
  });
}
