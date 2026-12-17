// Owner: M2.
import '../../../../core/constants/enums.dart';
import 'post_image.dart';

/// A community post (a row of the posts table) with its photos and counts.
/// Recommendations are discussion posts; finished projects are showcase posts.
class Post {
  /// The same limits as the posts table, and the most photos per post.
  static const maxTitle = 200;
  static const maxBody = 5000;
  static const maxPhotos = 4;

  /// Creates a post.
  Post({
    required this.id,
    required this.authorId,
    required this.hobbyId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.images = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
  });

  final String id;
  final String authorId;
  final String hobbyId; // the community the post belongs to
  final PostType type;
  final String? title; // optional, up to 200 characters
  final String body; // 1 to 5000 characters
  final DateTime createdAt;
  final List<PostImage> images; // from the post_images table
  final int likeCount; // counted from post_likes
  final int commentCount; // counted from comments
  final bool likedByMe; // the signed-in user liked it

  /// True for Q&A posts, which can have a best answer.
  bool get isQuestion => type == PostType.question;

  /// Builds a post from a database row, with photos and counts if loaded.
  factory Post.fromMap(Map<String, dynamic> map) {
    final imageRows = map['post_images'] as List? ?? [];
    final images = <PostImage>[
      for (final row in imageRows)
        PostImage.fromMap(row as Map<String, dynamic>),
    ];
    images.sort((a, b) => a.position.compareTo(b.position));

    return Post(
      id: map['id'] as String,
      authorId: map['author_id'] as String,
      hobbyId: map['hobby_id'] as String,
      type: PostType.values.byName(map['type'] as String),
      title: map['title'] as String?,
      body: map['body'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      images: images,
      likeCount: map['like_count'] as int? ?? 0,
      commentCount: map['comment_count'] as int? ?? 0,
      likedByMe: map['liked_by_me'] as bool? ?? false,
    );
  }

  /// Turns the post into a row of the posts table (photos and counts not included).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'author_id': authorId,
      'hobby_id': hobbyId,
      'type': type.name,
      'title': title,
      'body': body,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Returns a copy with new text, type or counts.
  Post copyWith({
    PostType? type,
    String? title,
    String? body,
    int? likeCount,
    int? commentCount,
    bool? likedByMe,
  }) {
    return Post(
      id: id,
      authorId: authorId,
      hobbyId: hobbyId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
      images: images,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }
}
