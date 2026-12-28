// Owner: M3.
import '../../../community/data/repositories/posts_repository.dart';
import '../../../events/data/models/event.dart';
import '../../../events/data/repositories/events_repository.dart';
import '../models/feed_item.dart';
import 'feed_repository.dart';

/// Builds the feed from M2's posts and events, through their contracts only.
/// It works for both the mock and the Supabase app: M2's providers decide
/// which data is behind the contracts.
class CommunityFeedRepository implements FeedRepository {
  /// Creates the repository on top of M2's two repositories.
  CommunityFeedRepository(this._posts, this._events);

  final PostsRepository _posts;
  final EventsRepository _events;

  @override
  Future<List<FeedItem>> getUpcomingEvents({
    List<String>? hobbyIds,
    int? governorateId,
    int limit = 10,
  }) async {
    final events = await _events.getUpcoming(hobbyIds: hobbyIds);
    // Already soonest first; put the events near you before the others.
    final here = <Event>[];
    final elsewhere = <Event>[];
    for (final event in events) {
      (event.governorateId == governorateId ? here : elsewhere).add(event);
    }
    return [
      for (final event in [...here, ...elsewhere].take(limit))
        FeedItem(
          id: event.id,
          kind: FeedItemKind.event,
          hobbyId: event.hobbyId,
          authorId: event.organizerId,
          title: event.title,
          body: event.description,
          createdAt: event.createdAt,
          imagePath: event.imagePath == null
              ? null
              : _events.getImageUrl(event.imagePath!),
          governorateId: event.governorateId,
          startsAt: event.startsAt,
          eventType: event.type,
          spotsLeft: event.spotsLeft,
          isMine: event.isGoing,
        ),
    ];
  }

  @override
  Future<List<FeedItem>> getPosts({
    List<String>? hobbyIds,
    int limit = 10,
  }) async {
    final posts = await _posts.getPosts(hobbyIds: hobbyIds, limit: limit);
    return [
      for (final post in posts)
        FeedItem(
          id: post.id,
          kind: FeedItemKind.post,
          hobbyId: post.hobbyId,
          authorId: post.authorId,
          title: post.title ?? '',
          body: post.body,
          createdAt: post.createdAt,
          imagePath: post.images.isEmpty
              ? null
              : _posts.getImageUrl(post.images.first.path),
          postType: post.type,
          likeCount: post.likeCount,
          commentCount: post.commentCount,
          isMine: post.likedByMe,
        ),
    ];
  }
}
