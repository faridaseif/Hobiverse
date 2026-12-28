// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../community/presentation/providers/community_changes_provider.dart';
import '../../../community/presentation/providers/community_repository_providers.dart';
import '../../../events/presentation/providers/events_repository_provider.dart';
import '../../../marketplace/data/models/listing.dart';
import '../../../marketplace/presentation/providers/current_user_provider.dart';
import '../../../marketplace/presentation/providers/listings_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../../marketplace/presentation/providers/nearby_listings_provider.dart';
import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../../data/models/feed_item.dart';
import '../../data/repositories/community_feed_repository.dart';
import '../../data/repositories/feed_repository.dart';

/// The feed's events and posts, from M2's repositories.
final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return CommunityFeedRepository(
    ref.watch(postsRepositoryProvider),
    ref.watch(eventsRepositoryProvider),
  );
});

// Removes the signed-in user's own listings.
List<Listing> _notMine(List<Listing> all, String me) {
  return [
    for (final listing in all)
      if (listing.sellerId != me) listing,
  ];
}

/// "For you": the newest listings of your hobbies (of all hobbies if none).
final forYouListingsProvider =
    AsyncNotifierProvider<ForYouListingsNotifier, List<Listing>>(
  ForYouListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the "For you" row.
class ForYouListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads again when your hobbies or the user change.
  @override
  Future<List<Listing>> build() async {
    ref.watch(listingsProvider); // new, sold or edited items
    final me = ref.watch(currentUserIdProvider);
    final hobbies = await ref.watch(myHobbiesProvider.future);
    final all = await ref
        .watch(listingsRepositoryProvider)
        .getListings(hobbyIds: hobbies, limit: 10);
    return _notMine(all, me);
  }
}

/// "Nearby": listings in the governorate picked in the marketplace.
final nearbyFeedListingsProvider =
    AsyncNotifierProvider<NearbyFeedListingsNotifier, List<Listing>>(
  NearbyFeedListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the "Nearby" row.
class NearbyFeedListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Loads again when the place or the user change.
  @override
  Future<List<Listing>> build() async {
    ref.watch(listingsProvider); // new, sold or edited items
    final me = ref.watch(currentUserIdProvider);
    final place = ref.watch(homeGovernorateProvider);
    final all = await ref
        .watch(listingsRepositoryProvider)
        .getListings(governorateId: place, limit: 10);
    return _notMine(all, me);
  }
}

/// Upcoming events for your hobbies, the ones near you first.
final feedEventsProvider =
    AsyncNotifierProvider<FeedEventsNotifier, List<FeedItem>>(
  FeedEventsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the events.
class FeedEventsNotifier extends AsyncNotifier<List<FeedItem>> {
  /// Loads again when your hobbies or the place change.
  @override
  Future<List<FeedItem>> build() async {
    ref.watch(currentUserIdProvider);
    ref.watch(communityChangesProvider); // likes, RSVPs, new posts
    final hobbies = await ref.watch(myHobbiesProvider.future);
    final place = ref.watch(homeGovernorateProvider);
    return ref
        .watch(feedRepositoryProvider)
        .getUpcomingEvents(hobbyIds: hobbies, governorateId: place, limit: 5);
  }
}

/// The newest posts from your hobby communities.
final feedPostsProvider =
    AsyncNotifierProvider<FeedPostsNotifier, List<FeedItem>>(
  FeedPostsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the posts.
class FeedPostsNotifier extends AsyncNotifier<List<FeedItem>> {
  /// Loads again when your hobbies change.
  @override
  Future<List<FeedItem>> build() async {
    ref.watch(currentUserIdProvider);
    ref.watch(communityChangesProvider); // likes, RSVPs, new posts
    final hobbies = await ref.watch(myHobbiesProvider.future);
    return ref
        .watch(feedRepositoryProvider)
        .getPosts(hobbyIds: hobbies, limit: 5);
  }

  /// Likes or unlikes a post, everywhere it is shown.
  Future<void> toggleLike(FeedItem post) async {
    final repository = ref.read(postsRepositoryProvider);
    if (post.isMine) {
      await repository.unlikePost(post.id);
    } else {
      await repository.likePost(post.id);
    }
    ref.read(communityChangesProvider.notifier).changed();
    await future;
  }
}
