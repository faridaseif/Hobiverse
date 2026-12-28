// Data that other people change while the app is open must show up.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/widgets/user_avatar.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';

import 'package:hobiverse/features/community/presentation/providers/post_providers.dart';
import 'package:hobiverse/features/chat/data/models/message.dart';
import 'package:hobiverse/features/chat/presentation/widgets/message_bubble.dart';
import 'package:hobiverse/features/community/presentation/providers/community_repository_providers.dart';
import 'package:hobiverse/features/community/presentation/widgets/person_avatar.dart';
import 'package:hobiverse/features/marketplace/data/models/offer.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/offers_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_offers_screen.dart';
import 'package:hobiverse/features/notifications/data/models/app_notification.dart';
import 'package:hobiverse/features/notifications/data/repositories/mock_notifications_repository.dart';
import 'package:hobiverse/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:hobiverse/features/profile/data/models/profile.dart';
import 'package:hobiverse/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:hobiverse/features/profile/presentation/providers/profile_providers.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

// Notifications that arrive when the test says so.
class _LiveNotifications extends MockNotificationsRepository {
  _LiveNotifications() : super(currentUser: () => mockFarida);
  final incoming = StreamController<AppNotification>.broadcast();

  @override
  Stream<AppNotification> watchNew() => incoming.stream;
}

// Counts how often the offers are loaded.
class _CountingMarket extends MockMarketplaceRepository {
  int loads = 0;

  @override
  Future<List<Offer>> getOffers() {
    loads++;
    return super.getOffers();
  }
}

// Everyone has a photo.
class _Photos extends MockProfileRepository {
  @override
  Future<Profile?> getProfile(String userId) async {
    return Profile(
      id: userId,
      username: 'salma',
      fullName: 'Salma Adel',
      avatarUrl: 'assets/images/hobbies/art.jpg',
      bio: null,
      governorateId: null,
      createdAt: DateTime(2026, 9, 1),
    );
  }
}

void main() {
  test('offers load again when an offer or review arrives', () async {
    final notifications = _LiveNotifications();
    final market = _CountingMarket();
    final container = ProviderContainer(overrides: [
      notificationsRepositoryProvider.overrideWithValue(notifications),
      marketplaceRepositoryProvider.overrideWithValue(market),
    ]);
    addTearDown(container.dispose);
    container.read(authProvider);
    container.listen(offersProvider, (_, __) {});
    await container.read(notificationsProvider.future);
    await container.read(offersProvider.future);

    // Sends one notification and returns how many loads it caused.
    Future<int> arrive(NotificationType type) async {
      final before = market.loads;
      notifications.incoming.add(AppNotification(
        id: 'new-${type.name}',
        actorId: mockSalma,
        type: type,
        entityId: null,
        readAt: null,
        createdAt: DateTime.now(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await container.read(offersProvider.future);
      return market.loads - before;
    }

    expect(await arrive(NotificationType.swapOffer), 1);
    expect(await arrive(NotificationType.review), 1);
    expect(await arrive(NotificationType.like), 0);
  });

  test('the comment count catches up with other people', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final posts = container.read(postsRepositoryProvider);
    container.listen(postDetailsProvider('post-6'), (_, __) {});
    container.listen(postCommentsProvider('post-6'), (_, __) {});
    final before = await container.read(postDetailsProvider('post-6').future);
    final mine = await posts.addComment(postId: 'post-6', body: 'Mine');
    // Someone else's comment, which this screen has not heard about.
    await posts.addComment(postId: 'post-6', body: 'Theirs');

    final comments = container.read(postCommentsProvider('post-6').notifier);
    await comments.updateComment(mine.id, 'Mine, edited');
    final after = await container.read(postDetailsProvider('post-6').future);
    expect(after!.commentCount, before!.commentCount + 2);
  });

  testWidgets('opening My offers looks for finished deals', (tester) async {
    final market = _CountingMarket();
    final container = ProviderContainer(overrides: [
      marketplaceRepositoryProvider.overrideWithValue(market),
    ]);
    addTearDown(container.dispose);
    container.listen(offersProvider, (_, __) {});
    await container.read(offersProvider.future);
    expect(market.loads, 1);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: appDelegates,
        home: MyOffersScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(market.loads, 2);
  });

  testWidgets('a profile photo shows next to the name', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(_Photos())],
      child: const MaterialApp(
        localizationsDelegates: appDelegates,
        home: PersonAvatar(userId: mockSalma, name: 'Salma'),
      ),
    ));
    await tester.pumpAndSettle();
    final avatar = tester.widget<UserAvatar>(find.byType(UserAvatar));
    expect(avatar.imageUrl, 'assets/images/hobbies/art.jpg');
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('English messages keep their direction in Arabic',
      (tester) async {
    Message message(String body) => Message.fromMap({
          'id': body,
          'conversation_id': 'c',
          'sender_id': mockSalma,
          'body': body,
          'image_path': null,
          'created_at': '2026-12-28T10:00:00Z',
        });
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appDelegates,
      home: Material(
        child: Column(children: [
          MessageBubble(message: message('Is it free?'), isMine: false),
          MessageBubble(message: message('متاح؟'), isMine: true),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    final english = tester.widget<Text>(find.text('Is it free?'));
    final arabic = tester.widget<Text>(find.text('متاح؟'));
    expect(english.textDirection, TextDirection.ltr);
    expect(arabic.textDirection, TextDirection.rtl);
  });
}
