// CONTRACT for posts, comments and likes. Owner: M2.
// Other members use ONLY this interface, never the tables directly.
import '../../../../core/constants/enums.dart';
import '../models/comment.dart';
import '../models/post.dart';

/// Posts, comments, replies, likes and best answers.
/// Only the author can change or delete their own post or comment.
abstract class PostsRepository {
  /// Posts, newest first. Every filter is optional.
  Future<List<Post>> getPosts({
    List<String>? hobbyIds,
    PostType? type,
    String? authorId,
    String? searchText,
    int limit = 20,
  });

  /// One post, or null if it was deleted.
  Future<Post?> getPostById(String postId);

  /// Creates a post as the signed-in user. [imagePaths] are local files to upload.
  Future<Post> createPost({
    required String hobbyId,
    required PostType type,
    String? title,
    required String body,
    List<String> imagePaths = const [],
  });

  /// Changes the type, title or text of the signed-in user's post.
  Future<Post> updatePost({
    required String postId,
    required PostType type,
    String? title,
    required String body,
  });

  /// Deletes the signed-in user's post with its comments, likes and photos.
  Future<void> deletePost(String postId);

  /// Likes a post. Liking twice does nothing.
  Future<void> likePost(String postId);

  /// Removes the signed-in user's like.
  Future<void> unlikePost(String postId);

  /// A post's comments and replies, oldest first.
  Future<List<Comment>> getComments(String postId);

  /// Adds a comment, or a reply when [parentId] is a top-level comment.
  Future<Comment> addComment({
    required String postId,
    required String body,
    String? parentId,
  });

  /// Changes the text of the signed-in user's comment.
  Future<Comment> updateComment({
    required String commentId,
    required String body,
  });

  /// Deletes the signed-in user's comment and its replies.
  Future<void> deleteComment(String commentId);

  /// Marks (or unmarks) the best answer. Question author only
  /// (the mark_best_answer database function).
  Future<void> markBestAnswer({required String commentId, bool isBest = true});

  /// The web address of a post photo, from its path.
  String getImageUrl(String path);
}
