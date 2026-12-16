// CONTRACT for feed. Owner: M3.
// Other members use ONLY this interface, never the tables directly.
import '../models/feed_item.dart';

/// The community parts of the home feed: events and posts.
/// (Listings come straight from M1's ListingsRepository.)
abstract class FeedRepository {
  /// Events that have not started yet, soonest first.
  /// Events in [governorateId] come before the others.
  Future<List<FeedItem>> getUpcomingEvents({
    List<String>? hobbyIds,
    int? governorateId,
    int limit = 10,
  });

  /// The newest community posts about [hobbyIds] (all hobbies when null).
  Future<List<FeedItem>> getPosts({List<String>? hobbyIds, int limit = 10});
}
