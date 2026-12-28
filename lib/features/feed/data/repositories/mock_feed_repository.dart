// Owner: M3.
import '../models/feed_item.dart';
import 'feed_repository.dart';
import 'mock_feed_data.dart';

/// Returns fake events and posts so the feed works before M2's are ready.
class MockFeedRepository implements FeedRepository {
  /// [now] is the current time; tests can pass a fixed one.
  MockFeedRepository({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  // Keeps the items of the given hobbies (all when the list is null or empty).
  List<FeedItem> _ofHobbies(List<FeedItem> items, List<String>? hobbyIds) {
    if (hobbyIds == null || hobbyIds.isEmpty) return items;
    return [
      for (final item in items)
        if (hobbyIds.contains(item.hobbyId)) item,
    ];
  }

  @override
  Future<List<FeedItem>> getUpcomingEvents({
    List<String>? hobbyIds,
    int? governorateId,
    int limit = 10,
  }) async {
    final now = _now();
    final events = [
      for (final event in _ofHobbies(mockFeedEvents(now), hobbyIds))
        if (event.startsAt!.isAfter(now)) event,
    ];
    // Soonest first, but events in your governorate before the others.
    events.sort((a, b) {
      final aHere = a.governorateId == governorateId ? 0 : 1;
      final bHere = b.governorateId == governorateId ? 0 : 1;
      if (aHere != bHere) return aHere.compareTo(bHere);
      return a.startsAt!.compareTo(b.startsAt!);
    });
    return events.take(limit).toList();
  }

  @override
  Future<List<FeedItem>> getPosts({
    List<String>? hobbyIds,
    int limit = 10,
  }) async {
    final posts = _ofHobbies(mockFeedPosts(_now()), hobbyIds);
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts.take(limit).toList();
  }
}
