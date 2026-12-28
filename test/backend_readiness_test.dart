// What the app needs to work with real, growing, shared data.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/widgets/session_scope.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';
import 'package:hobiverse/features/chat/data/repositories/mock_chat_repository.dart';
import 'package:hobiverse/features/chat/presentation/providers/chat_providers.dart';
import 'package:hobiverse/features/chat/presentation/screens/chat_screen.dart';
import 'package:hobiverse/features/chat/presentation/widgets/chat_photo.dart';
import 'package:hobiverse/features/chat/data/models/message.dart';
import 'package:hobiverse/features/events/data/models/event_exception.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_repository.dart';
import 'package:hobiverse/features/events/presentation/providers/events_repository_provider.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/marketplace/data/models/listing.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/listings_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/photo_picker_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

// A chat where the test decides when a message arrives.
class _LiveChat extends MockChatRepository {
  _LiveChat() : super(currentUser: () => mockFarida);
  final incoming = StreamController<Message>.broadcast();
  final read = <String>[];

  @override
  Stream<Message> watchNewMessages(String conversationId) => incoming.stream;

  @override
  Future<void> markRead(String conversationId) async =>
      read.add(conversationId);
}

class _Picker extends PhotoPicker {
  @override
  Future<List<String>> pick(ImageSource source, int room) async =>
      ['assets/images/listings/canon.jpg'];
}

Widget _app(ProviderContainer container, Widget home) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(localizationsDelegates: appDelegates, home: home),
  );
}

void main() {
  test('normal use never starts in mock mode', () {
    final source = File('lib/core/config/app_mode.dart').readAsStringSync();
    expect(source, contains('bool useMockData = false;'));
  });

  test('every database sort says which way it goes', () {
    // Supabase sorts newest first unless told otherwise, so events, comments
    // and messages came out backwards.
    final files = Directory('lib').listSync(recursive: true).whereType<File>();
    for (final file in files.where((f) => f.path.endsWith('.dart'))) {
      for (final sort
          in RegExp(r"\.order\([^)]*\)").allMatches(file.readAsStringSync())) {
        expect(sort.group(0), contains('ascending:'), reason: file.path);
      }
    }
  });

  test('the secret key file is ignored and never bundled', () {
    expect(File('.gitignore').readAsLinesSync().map((l) => l.trim()),
        containsAll(['.env', '.env.seed']));
    expect(File('pubspec.yaml').readAsStringSync(), isNot(contains('.seed')));
  });

  test('older listings load page by page without repeats', () async {
    var me = mockSalma;
    final repository = MockMarketplaceRepository(currentUser: () => me);

    for (var i = 0; i < 45; i++) {
      await repository.createListing(Listing(
        id: '',
        sellerId: '',
        hobbyId: 'hobby-art',
        type: ListingType.sell,
        condition: ListingCondition.good,
        status: ListingStatus.active,
        title: 'Brush $i',
        description: '',
        price: 10,
        swapFor: null,
        governorateId: 1,
        lat: null,
        lng: null,
        createdAt: DateTime.now(),
      ));
    }
    me = mockFarida;
    final container = ProviderContainer(overrides: [
      marketplaceRepositoryProvider.overrideWithValue(repository),
    ]);
    addTearDown(container.dispose);
    container.listen(listingsProvider, (_, __) {});
    final notifier = container.read(listingsProvider.notifier);
    expect((await container.read(listingsProvider.future)).length, 20);
    var pages = 1;
    while (notifier.hasMore) {
      await notifier.loadMore();
      pages++;
    }
    final all = container.read(listingsProvider).value!;
    expect(pages, 3);
    expect({for (final l in all) l.id}.length, all.length);
    // The 45 new ones and the older samples, without Farida's own.
    expect(all.length, 45 + 8);
    await notifier.setSearch('Brush 1');
    expect(container.read(listingsProvider).value!.length, 11);
  });

  test('only the organizer can change an event', () async {
    var me = mockSalma;
    final repository = MockEventsRepository(() => me);
    Future<void> rename(String title) => repository.updateEvent(
          'event-1',
          hobbyId: 'hobby-crochet',
          type: EventType.workshop,
          title: title,
          governorateId: 1,
          venue: 'Zamalek',
          startsAt: DateTime.now().add(const Duration(days: 1)),
          capacity: 12,
        );
    await rename('New name');
    final event = (await repository.getEventById('event-1'))!;
    expect(event.title, 'New name');
    expect(event.goingCount, 3); // RSVPs stay
    expect(event.imagePath, isNotNull); // and so does the photo
    me = mockOmar;
    await expectLater(rename('Mine now'), throwsA(isA<EventException>()));
  });

  testWidgets('the organizer edits an event from its page', (tester) async {
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(authProvider.notifier).testAs(mockSalma);
    await tester.pumpWidget(
        _app(container, const EventDetailsScreen(eventId: 'event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit event'));
    await tester.pumpAndSettle();
    final title = find.widgetWithText(TextFormField, 'Amigurumi for beginners');
    await tester.enterText(title, 'Amigurumi, part two');
    final places = find.widgetWithText(TextFormField, 'Places (optional)');
    await tester.enterText(places, '2'); // 3 people are going
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('3 people are already going'), findsOneWidget);
    await tester.enterText(places, '5');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Amigurumi, part two'), findsOneWidget);
    final saved =
        await container.read(eventsRepositoryProvider).getEventById('event-1');
    expect(saved!.capacity, 5);
    expect(saved.imagePath, 'assets/images/hobbies/crochet.jpg');
  });

  testWidgets('a photo can be sent in a chat', (tester) async {
    final container = ProviderContainer(
      overrides: [photoPickerProvider.overrideWithValue(_Picker())],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(
      container,
      const ChatScreen(conversationId: 'chat-1', otherUserId: mockSalma),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Send a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatPhoto), findsOneWidget);
    final chats = await container.read(conversationsProvider.future);
    expect(chats.first.id, 'chat-1');
    expect(chats.first.lastIsPhoto, true);
  });

  test('a message that arrives in an open chat is read at once', () async {
    final chat = _LiveChat();
    final container = ProviderContainer(
      overrides: [chatRepositoryProvider.overrideWithValue(chat)],
    );
    addTearDown(container.dispose);
    container.listen(chatMessagesProvider('chat-1'), (_, __) {});
    await container.read(chatMessagesProvider('chat-1').future);
    Message from(String sender) => Message(
          id: sender,
          conversationId: 'chat-1',
          senderId: sender,
          body: 'Friday works',
          createdAt: DateTime.now(),
        );
    chat.incoming.add(from(mockFarida));
    await Future<void>.delayed(Duration.zero);
    expect(chat.read, isEmpty); // your own message
    chat.incoming.add(from(mockSalma));
    await Future<void>.delayed(Duration.zero);
    expect(chat.read, ['chat-1']);
    expect(container.read(chatMessagesProvider('chat-1')).value!.length, 5);
  });

  testWidgets('a new session forgets filters and searches', (tester) async {
    late WidgetRef ref;
    late BuildContext context;
    await tester.pumpWidget(SessionScope(
      overrides: const [],
      child: Consumer(builder: (c, r, _) {
        ref = r;
        context = c;
        return const SizedBox();
      }),
    ));
    ref.read(listingsProvider.notifier).searchText = 'guitar';
    SessionScope.restart(context);
    await tester.pumpAndSettle();
    expect(ref.read(listingsProvider.notifier).searchText, '');
    await tester.pumpAndSettle();
  });

  test('both languages have the same texts', () async {
    Set<String> keys(String code) {
      final file = File('lib/l10n/app_$code.arb').readAsStringSync();
      final map = jsonDecode(file) as Map<String, dynamic>;
      return {
        for (final key in map.keys)
          if (!key.startsWith('@')) key,
      };
    }

    expect(keys('en'), keys('ar'));
  });
}
