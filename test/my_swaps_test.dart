import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/marketplace/data/models/swap_offer.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/mock_user_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_swaps_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show open, pumpApp;

// Mock data: offer-1 is Youssef's God of War (listing-5) for Farida's game
// (listing-4). offer-2 is Salma's car (listing-12) for Omar's LEGO (listing-8).
const _faridaGame = 'PS4 game: The Last of Us Part II';
const _youssefGame = 'PS4 game: God of War';

// A repository whose signed-in user can be changed by the test.
String _user = mockFarida;
MockMarketplaceRepository _repository(String user) {
  _user = user;
  return MockMarketplaceRepository(currentUser: () => _user);
}

Future<SwapOffer> _offer(
    MockMarketplaceRepository repository, String id) async {
  final offers = await repository.getSwapOffers();
  return offers.firstWhere((offer) => offer.id == id);
}

Future<ListingStatus> _status(
    MockMarketplaceRepository repository, String id) async {
  return (await repository.getListingById(id))!.status;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sending an offer shows it in Sent', (tester) async {
    final repository = _repository(mockFarida);
    await open(tester, repository, 'listing-8'); // Omar's LEGO
    await _tap(tester, find.text('Offer a Swap'));
    await _tap(tester, find.text('Leftover cotton yarn bundle'));
    await tester.enterText(find.byType(TextField), 'Yarn for your LEGO?');
    await _tap(tester, find.text('Send offer'));

    final offers = await repository.getSwapOffers();
    final sent = offers.firstWhere((offer) => offer.offererId == mockFarida);
    expect(sent.listingId, 'listing-8');
    expect(sent.offeredListingId, 'listing-3');
    expect(sent.status, SwapOfferStatus.pending);

    await pumpApp(tester, repository, const MySwapsScreen());
    await _tap(tester, find.widgetWithText(Tab, 'Sent'));
    expect(find.text('Yarn for your LEGO?'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Cancel offer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('accepting asks first, then reserves both items', (tester) async {
    final repository = _repository(mockFarida);
    await pumpApp(tester, repository, const MySwapsScreen());
    expect(find.text('Youssef'), findsOneWidget);
    expect(find.text(_youssefGame), findsOneWidget);
    expect(find.text(_faridaGame), findsOneWidget);

    // Backing out of the dialog changes nothing.
    await _tap(tester, find.text('Accept'));
    await _tap(tester, find.text('Cancel'));
    expect(
        (await _offer(repository, 'offer-1')).status, SwapOfferStatus.pending);

    await _tap(tester, find.text('Accept'));
    await _tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Accept')));
    expect(
        (await _offer(repository, 'offer-1')).status, SwapOfferStatus.accepted);
    expect(await _status(repository, 'listing-4'), ListingStatus.reserved);
    expect(await _status(repository, 'listing-5'), ListingStatus.reserved);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Decline'), findsNothing);

    await _tap(tester, find.text('Message'));
    expect(find.text('Chat coming soon'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('declining marks the offer and keeps the items', (tester) async {
    final repository = _repository(mockFarida);
    await pumpApp(tester, repository, const MySwapsScreen());
    await _tap(tester, find.text('Decline'));

    expect(
        (await _offer(repository, 'offer-1')).status, SwapOfferStatus.declined);
    expect(await _status(repository, 'listing-4'), ListingStatus.active);
    expect(await _status(repository, 'listing-5'), ListingStatus.active);
    expect(find.text('Declined'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
  });

  testWidgets('switching users updates both tabs at once', (tester) async {
    final repository = _repository(mockFarida);
    await pumpApp(tester, repository, const MySwapsScreen());
    expect(find.text('Youssef'), findsOneWidget);

    // What "Test as" does.
    _user = mockSalma;
    ProviderScope.containerOf(tester.element(find.byType(MySwapsScreen)))
        .read(mockUserProvider.notifier)
        .select(mockSalma);
    await tester.pumpAndSettle();

    expect(find.text('Youssef'), findsNothing);
    expect(find.text('No offers received yet.'), findsOneWidget);
    await _tap(tester, find.widgetWithText(Tab, 'Sent'));
    expect(find.text('Would you take my Technic car?'), findsOneWidget);

    await _tap(tester, find.text('LEGO Creator 3-in-1 set'));
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
  });

  testWidgets('cancelling, and both empty states, in Arabic', (tester) async {
    final repository = _repository(mockSalma);
    await pumpApp(tester, repository, const MySwapsScreen(), locale: 'ar');
    expect(find.text('لسه موصلكش أي عروض.'), findsOneWidget);
    await _tap(tester, find.widgetWithText(Tab, 'بعتها'));
    await _tap(tester, find.text('الغي العرض'));
    expect((await _offer(repository, 'offer-2')).status,
        SwapOfferStatus.cancelled);
    expect(find.text('ملغي'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final nobody = _repository(mockMariam);
    await pumpApp(tester, nobody, const SizedBox());
    await pumpApp(tester, nobody, const MySwapsScreen());
    await _tap(tester, find.widgetWithText(Tab, 'Sent'));
    expect(find.text("You haven't sent any offers yet."), findsOneWidget);
  });
}
