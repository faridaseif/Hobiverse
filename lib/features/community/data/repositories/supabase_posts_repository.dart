// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/constants/storage_buckets.dart';
import '../models/comment.dart';
import '../models/community_exception.dart';
import '../models/post.dart';
import 'posts_repository.dart';
import 'supabase_community_helpers.dart';

/// Posts, comments and likes stored in Supabase. Row level security and
/// triggers enforce the rules; errors become CommunityExceptions.
class SupabasePostsRepository implements PostsRepository {
  /// Uses the client from supabaseProvider.
  SupabasePostsRepository(this._client);
  final SupabaseClient _client;

  /// A post with its photos and like and comment counts.
  static const columns =
      '*, post_images(*), post_likes(count), comments(count)';

  /// Builds a Post from a row selected with [columns].
  /// [likedIds] are the posts the signed-in user liked.
  static Post postFromRow(Map<String, dynamic> row, Set<String> likedIds) {
    return Post.fromMap({
      ...row,
      'like_count': embeddedCount(row['post_likes']),
      'comment_count': embeddedCount(row['comments']),
      'liked_by_me': likedIds.contains(row['id']),
    });
  }

  // Turns rows into posts, with "liked by me" from one extra query.
  Future<List<Post>> _toPosts(List<Map<String, dynamic>> rows) async {
    final user = _client.auth.currentUser;
    var liked = <String>{};
    if (user != null && rows.isNotEmpty) {
      final likes = await _client
          .from('post_likes')
          .select('post_id')
          .eq('user_id', user.id)
          .inFilter('post_id', [for (final row in rows) row['id']]);
      liked = {for (final like in likes) like['post_id'] as String};
    }
    return [for (final row in rows) postFromRow(row, liked)];
  }

  @override
  Future<List<Post>> getPosts({
    List<String>? hobbyIds,
    PostType? type,
    String? authorId,
    String? searchText,
    int limit = 20,
  }) async {
    try {
      var query = _client.from('posts').select(columns);
      if (hobbyIds != null && hobbyIds.isNotEmpty) {
        query = query.inFilter('hobby_id', hobbyIds);
      }
      if (type != null) query = query.eq('type', type.name);
      if (authorId != null) query = query.eq('author_id', authorId);
      final search = cleanSearch(searchText);
      if (search.isNotEmpty) {
        query = query.or('title.ilike.%$search%,body.ilike.%$search%');
      }
      final rows =
          await query.order('created_at', ascending: false).limit(limit);
      return await _toPosts(rows);
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<Post?> getPostById(String postId) async {
    try {
      final row = await _client
          .from('posts')
          .select(columns)
          .eq('id', postId)
          .maybeSingle();
      if (row == null) return null;
      return (await _toPosts([row])).single;
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<Post> createPost({
    required String hobbyId,
    required PostType type,
    String? title,
    required String body,
    List<String> imagePaths = const [],
  }) async {
    final me = signedInUserId(_client);
    final cleanTitle = title?.trim() ?? '';
    final Map<String, dynamic> row;
    try {
      row = await _client
          .from('posts')
          .insert({
            'author_id': me,
            'hobby_id': hobbyId,
            'type': type.name,
            'title': cleanTitle.isEmpty ? null : cleanTitle,
            'body': body.trim(),
          })
          .select('id')
          .single();
    } catch (e) {
      throw communityError(e);
    }
    final postId = row['id'] as String;
    final uploaded = <String>[];
    try {
      for (var i = 0; i < imagePaths.length; i++) {
        final path = await uploadPostImage(_client, me, postId, imagePaths[i]);
        uploaded.add(path);
        await _client
            .from('post_images')
            .insert({'post_id': postId, 'path': path, 'position': i});
      }
    } catch (e) {
      // All or nothing: remove the half-made post and its photos.
      await _client.from('posts').delete().eq('id', postId);
      await removePostImages(_client, uploaded);
      throw communityError(e);
    }
    final post = await getPostById(postId);
    if (post == null) throw CommunityException(CommunityError.notFound);
    return post;
  }

  @override
  Future<Post> updatePost({
    required String postId,
    required PostType type,
    String? title,
    required String body,
  }) async {
    signedInUserId(_client);
    final cleanTitle = title?.trim() ?? '';
    final List<Map<String, dynamic>> changed;
    try {
      changed = await _client
          .from('posts')
          .update({
            'type': type.name,
            'title': cleanTitle.isEmpty ? null : cleanTitle,
            'body': body.trim(),
          })
          .eq('id', postId)
          .select('id');
    } catch (e) {
      throw communityError(e);
    }
    // Row level security changes nothing on someone else's post.
    if (changed.isEmpty) throw await _missingOrNotMine(postId);
    final post = await getPostById(postId);
    if (post == null) throw CommunityException(CommunityError.notFound);
    return post;
  }

  @override
  Future<void> deletePost(String postId) async {
    signedInUserId(_client);
    final post = await getPostById(postId);
    if (post == null) throw CommunityException(CommunityError.notFound);
    final List<Map<String, dynamic>> deleted;
    try {
      deleted =
          await _client.from('posts').delete().eq('id', postId).select('id');
    } catch (e) {
      throw communityError(e);
    }
    if (deleted.isEmpty) throw CommunityException(CommunityError.notOwner);
    // Image rows go with the post (on delete cascade); the files do not.
    await removePostImages(_client, [for (final i in post.images) i.path]);
  }

  @override
  Future<void> likePost(String postId) async {
    final me = signedInUserId(_client);
    try {
      await _client
          .from('post_likes')
          .insert({'post_id': postId, 'user_id': me});
    } catch (e) {
      if (isDuplicate(e)) return; // liking twice does nothing
      throw communityError(e);
    }
  }

  @override
  Future<void> unlikePost(String postId) async {
    final me = signedInUserId(_client);
    try {
      await _client
          .from('post_likes')
          .delete()
          .match({'post_id': postId, 'user_id': me});
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<List<Comment>> getComments(String postId) async {
    try {
      final rows = await _client
          .from('comments')
          .select()
          .eq('post_id', postId)
          .order('created_at', ascending: true);
      return [for (final row in rows) Comment.fromMap(row)];
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<Comment> addComment({
    required String postId,
    required String body,
    String? parentId,
  }) async {
    final me = signedInUserId(_client);
    try {
      final row = await _client
          .from('comments')
          .insert({
            'post_id': postId,
            'author_id': me,
            'parent_id': parentId,
            'body': body.trim(),
          })
          .select()
          .single();
      return Comment.fromMap(row);
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  Future<Comment> updateComment({
    required String commentId,
    required String body,
  }) async {
    signedInUserId(_client);
    final List<Map<String, dynamic>> rows;
    try {
      // Only body can be changed (column grant).
      rows = await _client
          .from('comments')
          .update({'body': body.trim()})
          .eq('id', commentId)
          .select();
    } catch (e) {
      throw communityError(e);
    }
    if (rows.isEmpty) throw CommunityException(CommunityError.notOwner);
    return Comment.fromMap(rows.single);
  }

  @override
  Future<void> deleteComment(String commentId) async {
    signedInUserId(_client);
    final List<Map<String, dynamic>> deleted;
    try {
      deleted = await _client
          .from('comments')
          .delete()
          .eq('id', commentId)
          .select('id');
    } catch (e) {
      throw communityError(e);
    }
    if (deleted.isEmpty) throw CommunityException(CommunityError.notOwner);
  }

  @override
  Future<void> markBestAnswer({
    required String commentId,
    bool isBest = true,
  }) async {
    signedInUserId(_client);
    try {
      await _client.rpc('mark_best_answer', params: {
        'target_comment_id': commentId,
        'is_best': isBest,
      });
    } catch (e) {
      throw communityError(e);
    }
  }

  @override
  String getImageUrl(String path) {
    return _client.storage.from(StorageBuckets.postImages).getPublicUrl(path);
  }

  // Not found when the post is gone, otherwise not yours.
  Future<CommunityException> _missingOrNotMine(String postId) async {
    final post = await getPostById(postId);
    return CommunityException(
      post == null ? CommunityError.notFound : CommunityError.notOwner,
    );
  }
}
