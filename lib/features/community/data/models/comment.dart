// Owner: M2.
/// A comment or a reply on a post (a row of the comments table).
class Comment {
  /// The same limit as the comments table.
  static const maxBody = 2000;

  /// Creates a comment. A reply has the id of a top-level comment in [parentId].
  Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.parentId,
    required this.body,
    required this.isBestAnswer,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String authorId;
  final String? parentId; // null for a top-level comment
  final String body; // 1 to 2000 characters
  final bool isBestAnswer; // set only through mark_best_answer
  final DateTime createdAt;

  /// True when this comment answers another comment.
  bool get isReply => parentId != null;

  /// Builds a comment from a database row.
  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      authorId: map['author_id'] as String,
      parentId: map['parent_id'] as String?,
      body: map['body'] as String,
      isBestAnswer: map['is_best_answer'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the comment into a row of the comments table.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'post_id': postId,
      'author_id': authorId,
      'parent_id': parentId,
      'body': body,
      'is_best_answer': isBestAnswer,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Returns a copy with new text or a new best-answer mark.
  Comment copyWith({String? body, bool? isBestAnswer}) {
    return Comment(
      id: id,
      postId: postId,
      authorId: authorId,
      parentId: parentId,
      body: body ?? this.body,
      isBestAnswer: isBestAnswer ?? this.isBestAnswer,
      createdAt: createdAt,
    );
  }
}
