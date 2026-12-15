import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/features/chat/data/repositories/mock_chat_repository.dart';
import 'package:hobiverse/features/chat/presentation/screens/chat_screen.dart';
import 'package:hobiverse/features/chat/presentation/screens/conversations_screen.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show open, pumpApp;

void main() {
  group('MockChatRepository', () {
    test('one chat per pair of users per listing', () async {
      var me = 'user-salma';
      final chat = MockChatRepository(currentUser: () => me);
      final same =
          await chat.openConversation('user-farida', listingId: 'listing-9');
      expect(same, 'chat-1');
      final other =
          await chat.openConversation('user-farida', listingId: 'listing-1');
      expect(other, isNot('chat-1'));

      // Farida sees the same chat from her side.
      me = 'user-farida';
      expect(
        await chat.openConversation('user-salma', listingId: 'listing-9'),
        'chat-1',
      );
    });

    test('unread until opened, and not your own messages', () async {
      final chat = MockChatRepository(currentUser: () => 'user-farida');
      var chats = await chat.getConversations();
      final omar = chats.firstWhere((c) => c.otherUserId == 'user-omar');
      expect(omar.isUnread, isTrue);
      await chat.markRead(omar.id);
      chats = await chat.getConversations();
      expect(chats.firstWhere((c) => c.id == omar.id).isUnread, isFalse);

      await chat.sendMessage(omar.id, 'Thanks!');
      chats = await chat.getConversations();
      expect(chats.first.id, omar.id); // newest first
      expect(chats.first.isUnread, isFalse);
    });

    test('you can not chat with yourself', () async {
      final chat = MockChatRepository(currentUser: () => 'user-farida');
      expect(() => chat.openConversation('user-farida'), throwsException);
    });
  });

  testWidgets('inbox lists chats; a chat shows and sends messages',
      (tester) async {
    await pumpApp(
        tester, MockMarketplaceRepository(), const ConversationsScreen());
    expect(find.text('Salma Adel'), findsOneWidget);
    expect(find.text('Omar Khaled'), findsOneWidget);
    expect(find.text('Could we meet in Nasr City on Friday?'), findsOneWidget);

    await tester.tap(find.text('Salma Adel'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.text('About: Stand mixer, 5 litre bowl'), findsOneWidget);
    expect(find.text('Yes it is 😊 It works perfectly.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Friday works, 5pm?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Friday works, 5pm?'), findsOneWidget);
    // The box is empty again.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Friday works, 5pm?'), findsOneWidget); // the preview
  });

  testWidgets('Message on a listing opens a new chat with the seller',
      (tester) async {
    // listing-1 belongs to someone else, so Farida sees the buyer bar.
    await open(tester, MockMarketplaceRepository(), 'listing-1');
    await tester.tap(find.text('Message'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.text('No messages yet. Say hello!'), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('chat screens fit a small phone in $locale', (tester) async {
      await pumpApp(
        tester,
        MockMarketplaceRepository(),
        const ConversationsScreen(),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
