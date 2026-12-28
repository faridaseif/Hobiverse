import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_preferences.dart';
import 'package:hobiverse/core/config/locale_provider.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/theme/theme_mode_provider.dart';
import 'package:hobiverse/core/utils/error_text.dart';
import 'package:hobiverse/features/community/presentation/providers/communities_provider.dart';
import 'package:hobiverse/features/community/presentation/providers/community_details_provider.dart';
import 'package:hobiverse/features/community/presentation/providers/post_providers.dart';
import 'package:hobiverse/features/community/presentation/widgets/member_listings.dart';
import 'package:hobiverse/features/events/presentation/providers/event_details_provider.dart';
import 'package:hobiverse/features/events/presentation/providers/my_events_provider.dart';
import 'package:hobiverse/features/feed/presentation/providers/feed_providers.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/nearby_listings_provider.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/seller_names_provider.dart';
import 'package:hobiverse/features/onboarding/presentation/providers/my_hobbies_provider.dart';
import 'package:hobiverse/features/profile/presentation/providers/profile_providers.dart';
import 'package:hobiverse/l10n/app_localizations_ar.dart';
import 'package:hobiverse/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What one member's feature changes must show up in the others' features.
/// These run on the mock data, through the same providers as the app.
void main() {
  late ProviderContainer app;

  setUp(() {
    app = ProviderContainer();
    addTearDown(app.dispose);
  });

  test('joining a community adds it to your hobbies and your feed', () async {
    app.listen(feedPostsProvider, (_, __) {});
    final before = await app.read(feedPostsProvider.future);
    expect(before.any((p) => p.hobbyId == 'hobby-gaming'), isFalse);

    final communities = await app.read(communitiesProvider.future);
    final gaming = communities.firstWhere((c) => c.slug == 'gaming');
    await app.read(communitiesProvider.notifier).toggleJoin(gaming);

    expect(await app.read(myHobbiesProvider.future), contains('hobby-gaming'));
    final after = await app.read(feedPostsProvider.future);
    expect(after.any((p) => p.hobbyId == 'hobby-gaming'), isTrue);
  });

  test('picking hobbies in onboarding joins their communities', () async {
    await app.read(myHobbiesProvider.future);
    await app.read(myHobbiesProvider.notifier).save(['hobby-lego']);
    final communities = await app.read(communitiesProvider.future);
    final joined = communities.where((c) => c.isJoined).map((c) => c.slug);
    expect(joined, ['lego']);
  });

  test('a new post appears in the feed', () async {
    app.listen(feedPostsProvider, (_, __) {});
    app.listen(communityPostsProvider('hobby-art'), (_, __) {});
    await app.read(
      communityPostsProvider('hobby-art').future,
    );
    await app.read(communityPostsProvider('hobby-art').notifier).createPost(
          type: PostType.discussion,
          title: 'Gouache night',
          body: 'Who is in?',
        );
    final feed = await app.read(feedPostsProvider.future);
    expect(feed.first.title, 'Gouache night');
    expect(feed.first.authorId, mockFarida);
  });

  test('a like and a comment on a post update the feed', () async {
    app.listen(feedPostsProvider, (_, __) {});
    app.listen(postDetailsProvider('post-3'), (_, __) {});
    app.listen(postCommentsProvider('post-3'), (_, __) {});
    final post = (await app.read(postDetailsProvider('post-3').future))!;
    await app.read(postDetailsProvider('post-3').notifier).toggleLike();
    await app
        .read(postCommentsProvider('post-3').notifier)
        .addComment('Thanks!');

    final feed = await app.read(feedPostsProvider.future);
    final item = feed.firstWhere((p) => p.id == 'post-3');
    expect(item.isMine, !post.likedByMe);
    expect(item.commentCount, post.commentCount + 1);

    // And the other way: a like in the feed shows on the post.
    await app.read(feedPostsProvider.notifier).toggleLike(item);
    app.invalidate(postDetailsProvider('post-3'));
    final again = (await app.read(postDetailsProvider('post-3').future))!;
    expect(again.likedByMe, post.likedByMe);
  });

  test('an RSVP shows in the feed and in My events', () async {
    app.listen(feedEventsProvider, (_, __) {});
    app.listen(myEventsProvider, (_, __) {});
    app.listen(eventDetailsProvider('event-3'), (_, __) {});
    await app.read(eventDetailsProvider('event-3').future);
    await app.read(eventDetailsProvider('event-3').notifier).toggleRsvp();

    final feed = await app.read(feedEventsProvider.future);
    expect(feed.firstWhere((e) => e.id == 'event-3').isMine, isTrue);
    final mine = await app.read(myEventsProvider.future);
    expect(mine.any((e) => e.id == 'event-3'), isTrue);
    expect(mine.any((e) => e.id == 'event-6'), isTrue); // Farida hosts it
  });

  test('editing your profile changes your name and your city', () async {
    app.listen(sellerNameProvider(mockFarida), (_, __) {});
    app.listen(homeGovernorateProvider, (_, __) {});
    final profile = (await app.read(myProfileProvider.future))!;
    await app.read(profileByIdProvider(mockFarida).future);
    expect(app.read(sellerNameProvider(mockFarida)), 'Farida Seif');

    await app.read(myProfileProvider.notifier).save(
          profile.copyWith(fullName: 'Farida S.', governorateId: 3),
        );
    await app.read(profileByIdProvider(mockFarida).future);
    expect(app.read(sellerNameProvider(mockFarida)), 'Farida S.');
    expect(app.read(homeGovernorateProvider), 3);
  });

  test('a member page lists only that member\'s active items', () async {
    app.listen(memberListingsProvider(mockSalma), (_, __) {});
    final items = await app.read(memberListingsProvider(mockSalma).future);
    expect(items, isNotEmpty);
    expect(items.every((l) => l.sellerId == mockSalma), isTrue);
  });

  test('the theme and the language are remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final saved = await SharedPreferences.getInstance();
    ProviderContainer open() {
      final container = ProviderContainer(
        overrides: [preferencesProvider.overrideWithValue(saved)],
      );
      addTearDown(container.dispose);
      return container;
    }

    final first = open();
    expect(first.read(localeProvider), isNull); // follows the device
    first.read(themeModeProvider.notifier).toggle();
    first.read(localeProvider.notifier).toggle('en');

    final second = open(); // the app opened again
    expect(second.read(themeModeProvider), ThemeMode.dark);
    expect(second.read(localeProvider), const Locale('ar'));
  });

  test('errors are in the user\'s language, unknown ones are general', () {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();
    final wrong = Exception('Wrong email or password');
    expect(localizedError(en, wrong), en.errorWrongLogin);
    expect(localizedError(ar, wrong), ar.errorWrongLogin);
    expect(localizedError(ar, StateError('x')), ar.somethingWentWrong);
  });
}
