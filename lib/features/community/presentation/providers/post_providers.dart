// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../data/models/comment.dart';
import '../../data/models/post.dart';
import 'communities_provider.dart';
import 'community_changes_provider.dart';
import 'community_details_provider.dart';
import 'community_repository_providers.dart';
import 'community_session_provider.dart';

/// One post with its counts (null once it is deleted).
final postDetailsProvider = AsyncNotifierProvider.autoDispose
    .family<PostDetailsNotifier, Post?, String>(
  PostDetailsNotifier.new,
  retry: (count, error) => null,
);

/// Loads one post; likes, edits and deletes it.
/// Every method rethrows errors so the screen can show a SnackBar.
class PostDetailsNotifier extends AsyncNotifier<Post?> {
  /// Remembers which post to load.
  PostDetailsNotifier(this.postId);

  final String postId;

  /// Loads the post (the like mark depends on the signed-in user).
  @override
  Future<Post?> build() {
    ref.watch(communityCurrentUserProvider);
    return ref.watch(postsRepositoryProvider).getPostById(postId);
  }

  /// Likes the post, or removes the like.
  Future<void> toggleLike() async {
    final post = state.value;
    if (post == null) return;
    final repository = ref.read(postsRepositoryProvider);
    if (post.likedByMe) {
      await repository.unlikePost(postId);
    } else {
      await repository.likePost(postId);
    }
    await _reload(post.hobbyId);
  }

  /// Saves new text or a new type (author only).
  Future<void> updatePost({
    required PostType type,
    String? title,
    required String body,
  }) async {
    final post = await ref.read(postsRepositoryProvider).updatePost(
          postId: postId,
          type: type,
          title: title,
          body: body,
        );
    // A question that became a discussion loses its best answer.
    ref.invalidate(postCommentsProvider(postId));
    await _reload(post.hobbyId);
  }

  /// Deletes the post with its comments and likes (author only).
  Future<void> deletePost() async {
    final post = state.value;
    await ref.read(postsRepositoryProvider).deletePost(postId);
    if (post != null) {
      ref.invalidate(communityDetailsProvider(post.hobbyId));
      ref.invalidate(communitiesProvider);
      await _reload(post.hobbyId);
    }
  }

  // Loads this post and its community's list again.
  Future<void> _reload(String hobbyId) async {
    ref.read(communityChangesProvider.notifier).changed();
    ref.invalidate(communityPostsProvider(hobbyId));
    ref.invalidateSelf();
    await future;
  }
}

/// A post's comments and replies, oldest first.
final postCommentsProvider = AsyncNotifierProvider.autoDispose
    .family<PostCommentsNotifier, List<Comment>, String>(
  PostCommentsNotifier.new,
  retry: (count, error) => null,
);

/// Loads, adds, edits and deletes comments, and picks the best answer.
/// Every method rethrows errors so the screen can show a SnackBar.
class PostCommentsNotifier extends AsyncNotifier<List<Comment>> {
  /// Remembers which post the comments belong to.
  PostCommentsNotifier(this.postId);

  final String postId;

  /// Loads the comments.
  @override
  Future<List<Comment>> build() {
    return ref.watch(postsRepositoryProvider).getComments(postId);
  }

  /// Adds a comment, or a reply when [parentId] is given.
  Future<void> addComment(String body, {String? parentId}) async {
    await ref
        .read(postsRepositoryProvider)
        .addComment(postId: postId, body: body, parentId: parentId);
    await _reload(countChanged: true);
  }

  /// Changes the text of your own comment.
  Future<void> updateComment(String commentId, String body) async {
    await ref
        .read(postsRepositoryProvider)
        .updateComment(commentId: commentId, body: body);
    await _reload();
  }

  /// Deletes your own comment and its replies.
  Future<void> deleteComment(String commentId) async {
    await ref.read(postsRepositoryProvider).deleteComment(commentId);
    await _reload(countChanged: true);
  }

  /// Marks the comment as the best answer, or removes the mark.
  Future<void> toggleBestAnswer(Comment comment) async {
    await ref.read(postsRepositoryProvider).markBestAnswer(
          commentId: comment.id,
          isBest: !comment.isBestAnswer,
        );
    await _reload();
  }

  // Loads the comments again, and the post's count if it changed.
  Future<void> _reload({bool countChanged = false}) async {
    if (countChanged) {
      ref.read(communityChangesProvider.notifier).changed();
      final post = ref.read(postDetailsProvider(postId)).value;
      if (post != null) ref.invalidate(communityPostsProvider(post.hobbyId));
      ref.invalidate(postDetailsProvider(postId));
    }
    ref.invalidateSelf();
    await future;
  }
}
