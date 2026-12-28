import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/chat/presentation/screens/chat_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_member_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_offers_screen.dart';
import 'package:hobiverse/features/notifications/data/models/app_notification.dart';
import 'package:hobiverse/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:hobiverse/features/profile/presentation/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show pumpApp;

void main() {
  test('swap_offer in the database is swapOffer in Dart and back', () {
    final n = AppNotification.fromMap({
      'id': 'n',
      'actor_id': 'a',
      'type': 'swap_offer',
      'entity_id': null,
      'read_at': null,
      'created_at': '2026-12-15T10:00:00Z',
    });
    expect(n.type, NotificationType.swapOffer);
    expect(n.isRead, isFalse);
    expect(n.toMap()['type'], 'swap_offer');
  });

  testWidgets('the bell shows unread count and opens the list', (tester) async {
    await pumpApp(tester, MockMarketplaceRepository(), const ProfileScreen());
    // Farida has 3 unread (and 3 listings, so look inside the badge).
    final badge = find.descendant(
      of: find.byType(Badge),
      matching: find.text('3'),
    );
    expect(badge, findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Salma Adel sent you a message'), findsOneWidget);
    expect(find.text('Mariam Fathy started following you'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(badge, findsNothing);
  });

  testWidgets('tapping opens the chat or the offers', (tester) async {
    await pumpApp(
        tester, MockMarketplaceRepository(), const NotificationsScreen());
    await tester.tap(find.text('Salma Adel sent you a message'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Offer update from Youssef Ali'));
    await tester.pumpAndSettle();
    expect(find.byType(MyOffersScreen), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Omar Khaled liked your post'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);
    expect(find.text('Acrylic or gouache for beginners?'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mariam Fathy started following you'));
    await tester.pumpAndSettle();
    expect(find.byType(CommunityMemberScreen), findsOneWidget);
  });

  testWidgets('swiping deletes a notification', (tester) async {
    await pumpApp(
        tester, MockMarketplaceRepository(), const NotificationsScreen());
    await tester.drag(
      find.text('Mariam Fathy started following you'),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mariam Fathy started following you'), findsNothing);
    expect(find.text('Notification deleted'), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('notifications fit a small phone in $locale', (tester) async {
      await pumpApp(
        tester,
        MockMarketplaceRepository(),
        const NotificationsScreen(),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
