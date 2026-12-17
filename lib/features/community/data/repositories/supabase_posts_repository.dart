// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../models/comment.dart';
import '../models/post.dart';
import 'posts_repository.dart';

/// The real implementation backed by Supabase (posts, post_images, comments,
/// post_likes; best answers through the mark_best_answer function). Phase 7.
class SupabasePostsRepository implements PostsRepository {
  /// Uses the client from supabaseProvider.
  SupabasePostsRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<Post>> getPosts({
    List<String>? hobbyIds,
    PostType? type,
    String? authorId,
    String? searchText,
    int limit = 20,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Post?> getPostById(String postId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Post> createPost({
    required String hobbyId,
    required PostType type,
    String? title,
    required String body,
    List<String> imagePaths = const [],
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Post> updatePost({
    required String postId,
    required PostType type,
    String? title,
    required String body,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> deletePost(String postId) => throw UnimplementedError('Phase 7');

  @override
  Future<void> likePost(String postId) => throw UnimplementedError('Phase 7');

  @override
  Future<void> unlikePost(String postId) => throw UnimplementedError('Phase 7');

  @override
  Future<List<Comment>> getComments(String postId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Comment> addComment({
    required String postId,
    required String body,
    String? parentId,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Comment> updateComment({
    required String commentId,
    required String body,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> deleteComment(String commentId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> markBestAnswer({
    required String commentId,
    bool isBest = true,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  String getImageUrl(String path) => throw UnimplementedError('Phase 7');
}
