// Owner: M2.
/// A photo attached to a post (a row of the post_images table).
class PostImage {
  /// Creates a post photo.
  PostImage({
    required this.id,
    required this.postId,
    required this.path,
    required this.position,
  });

  final String id;
  final String postId;
  final String path; // object path in the post-images bucket
  final int position; // 0 is shown first

  /// Builds a photo from a database row.
  factory PostImage.fromMap(Map<String, dynamic> map) {
    return PostImage(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      path: map['path'] as String,
      position: map['position'] as int? ?? 0,
    );
  }

  /// Turns the photo into a row of the post_images table.
  Map<String, dynamic> toMap() {
    return {'id': id, 'post_id': postId, 'path': path, 'position': position};
  }
}
