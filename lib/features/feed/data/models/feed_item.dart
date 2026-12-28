// Owner: M3.
import '../../../../core/constants/enums.dart';

/// What a feed entry is.
enum FeedItemKind { event, post }

/// One entry in the home feed: an upcoming event or a community post.
/// It holds only what the feed shows; M2 owns the full events and posts.
class FeedItem {
  /// Creates an entry. Events have [startsAt], [eventType] and [spotsLeft].
  FeedItem({
    required this.id,
    required this.kind,
    required this.hobbyId,
    required this.authorId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.imagePath,
    this.governorateId,
    this.startsAt,
    this.eventType,
    this.spotsLeft,
    this.likeCount = 0,
    this.commentCount = 0,
    this.postType,
    this.isMine = false,
  });

  final String id;
  final FeedItemKind kind;
  final String hobbyId;
  final String authorId; // who posted it or hosts the event
  final String title;
  final String body;
  final DateTime createdAt;
  final String? imagePath;
  final int? governorateId; // where the event is
  final DateTime? startsAt;
  final EventType? eventType;
  final int? spotsLeft; // null means no limit
  final int likeCount;
  final int commentCount;
  final PostType? postType;
  final bool isMine; // you liked the post, or you are going to the event

  /// Builds an entry from a map (for example a row M2's repository returns).
  factory FeedItem.fromMap(Map<String, dynamic> map) {
    final type = map['event_type'] as String?;
    final starts = map['starts_at'] as String?;
    final kind = map['post_type'] as String?;
    return FeedItem(
      id: map['id'] as String,
      kind: FeedItemKind.values.byName(map['kind'] as String),
      hobbyId: map['hobby_id'] as String,
      authorId: map['author_id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      imagePath: map['image_path'] as String?,
      governorateId: map['governorate_id'] as int?,
      startsAt: starts == null ? null : DateTime.parse(starts),
      eventType: type == null ? null : EventType.values.byName(type),
      spotsLeft: map['spots_left'] as int?,
      likeCount: map['like_count'] as int? ?? 0,
      commentCount: map['comment_count'] as int? ?? 0,
      postType: kind == null ? null : PostType.values.byName(kind),
      isMine: map['is_mine'] as bool? ?? false,
    );
  }

  /// Turns the entry into a map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kind': kind.name,
      'hobby_id': hobbyId,
      'author_id': authorId,
      'title': title,
      'body': body,
      'created_at': createdAt.toIso8601String(),
      'image_path': imagePath,
      'governorate_id': governorateId,
      'starts_at': startsAt?.toIso8601String(),
      'event_type': eventType?.name,
      'spots_left': spotsLeft,
      'like_count': likeCount,
      'comment_count': commentCount,
      'post_type': postType?.name,
      'is_mine': isMine,
    };
  }
}
