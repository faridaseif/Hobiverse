// Owner: M3.
import '../models/feed_item.dart';
import 'feed_repository.dart';

/// The real feed. A feature never reads another feature's tables, so this
/// waits for M2's contracts: PostsRepository.getPosts({hobbyIds, limit}) and
/// EventsRepository.getUpcoming({hobbyIds, governorateId}). Until they exist
/// it returns empty lists and the feed shows its "nothing yet" messages.
class SupabaseFeedRepository implements FeedRepository {
  // TODO(M3): call M2's EventsRepository.getUpcoming and map to FeedItem.
  @override
  Future<List<FeedItem>> getUpcomingEvents({
    List<String>? hobbyIds,
    int? governorateId,
    int limit = 10,
  }) async {
    return [];
  }

  // TODO(M3): call M2's PostsRepository.getPosts and map to FeedItem.
  @override
  Future<List<FeedItem>> getPosts({
    List<String>? hobbyIds,
    int limit = 10,
  }) async {
    return [];
  }
}
