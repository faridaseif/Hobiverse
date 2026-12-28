import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_store.dart';
import 'package:hobiverse/features/community/data/repositories/mock_posts_repository.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_repository.dart';
import 'package:hobiverse/features/discovery/data/models/hobby_guide.dart';
import 'package:hobiverse/features/discovery/data/repositories/listings_starter_kit_repository.dart';
import 'package:hobiverse/features/discovery/data/repositories/mock_discovery_data.dart';
import 'package:hobiverse/features/discovery/data/repositories/mock_hobbies_repository.dart';
import 'package:hobiverse/features/feed/data/models/feed_item.dart';
import 'package:hobiverse/features/feed/data/repositories/community_feed_repository.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';

ListingsStarterKitRepository kitBuilder(String me) {
  return ListingsStarterKitRepository(
    hobbies: MockHobbiesRepository(),
    listings: MockMarketplaceRepository(currentUser: () => me),
    currentUserId: () => me,
  );
}

void main() {
  test('every hobby has a guide, and guides survive toMap and fromMap', () {
    final hobbies = mockDiscoveryHobbies();
    final guides = mockGuides();
    for (final hobby in hobbies) {
      expect(guides.where((g) => g.hobbyId == hobby.id), hasLength(1));
    }
    for (final guide in guides) {
      expect(HobbyGuide.fromMap(guide.toMap()).toMap(), guide.toMap());
      expect(guide.steps(false), isNotEmpty);
      expect(guide.steps(true).length, guide.steps(false).length);
      expect(guide.minCost, lessThanOrEqualTo(guide.maxCost));
    }
  });

  test('steps drop list numbers and dashes', () {
    final guide = HobbyGuide.fromMap({
      'id': 'g',
      'hobby_id': 'h',
      'title_en': 't',
      'title_ar': 't',
      'body_en': '1. First\n- Second\n\nThird',
      'body_ar': '',
      'starter_items': [],
    });
    expect(guide.steps(false), ['First', 'Second', 'Third']);
    expect(guide.difficulty, 1); // old rows without a level are easy
  });

  test('a kit matches real listings and stays within the budget', () async {
    final kit = await kitBuilder(mockFarida)
        .buildKit(hobbyId: 'hobby-photography', budget: 10000);
    expect(kit.found.single.listing!.id, 'listing-1'); // the Canon camera
    expect(kit.total, 9500);
    expect(kit.left, 500);
    expect(kit.missing, isNotEmpty);
  });

  test('a small budget finds nothing but still lists what is needed', () async {
    final kit = await kitBuilder(mockFarida)
        .buildKit(hobbyId: 'hobby-photography', budget: 500);
    expect(kit.found, isEmpty);
    expect(kit.lines.length, mockGuides().first.starterItems.length);
  });

  test('giveaways are free kit items and your own listings are skipped',
      () async {
    final forSalma = await kitBuilder(mockSalma)
        .buildKit(hobbyId: 'hobby-crochet', budget: 100);
    expect(forSalma.found.single.listing!.id, 'listing-3'); // free yarn
    expect(forSalma.total, 0);

    final forFarida = await kitBuilder(mockFarida)
        .buildKit(hobbyId: 'hobby-crochet', budget: 100);
    expect(forFarida.found, isEmpty); // the yarn is hers
  });

  test('the feed shows M2 events and posts, nearby events first', () async {
    final repository = CommunityFeedRepository(
      MockPostsRepository(MockCommunityStore(), () => mockFarida),
      MockEventsRepository(() => mockFarida),
    );
    final events = await repository.getUpcomingEvents(governorateId: 2);
    expect(
      events.every((e) => e.startsAt!.isAfter(DateTime.now())),
      isTrue,
    );
    expect(events.first.governorateId, 2);

    final posts = await repository.getPosts(hobbyIds: ['hobby-music']);
    expect(posts.every((p) => p.hobbyId == 'hobby-music'), isTrue);
    for (final item in [...events, ...posts]) {
      expect(FeedItem.fromMap(item.toMap()).toMap(), item.toMap());
    }
  });
}
