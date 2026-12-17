// Owner: M2.
import '../../../../core/constants/enums.dart';
import '../models/comment.dart';
import '../models/community_exception.dart';
import '../models/post.dart';
import '../models/post_image.dart';
import 'mock_community_store.dart';
import 'posts_repository.dart';

/// Keeps posts, comments and likes in memory and follows the same rules
/// as the database (owner-only writes, one level of replies, best answers).
class MockPostsRepository implements PostsRepository {
  /// [currentUser] says who is signed in ('' means nobody).
  MockPostsRepository(this._store, this._currentUser);

  final MockCommunityStore _store;
  final String Function() _currentUser;

  // Adds the like and comment counts for the signed-in user.
  Post _withCounts(Post post) {
    final likes = _store.likes[post.id] ?? [];
    return post.copyWith(
      likeCount: likes.length,
      commentCount: _store.comments.where((c) => c.postId == post.id).length,
      likedByMe: likes.contains(_currentUser()),
    );
  }

  @override
  Future<List<Post>> getPosts({
    List<String>? hobbyIds,
    PostType? type,
    String? authorId,
    String? searchText,
    int limit = 20,
  }) async {
    final search = (searchText ?? '').trim().toLowerCase();
    final result = _store.posts.where((p) {
      if (hobbyIds != null && hobbyIds.isNotEmpty) {
        if (!hobbyIds.contains(p.hobbyId)) return false;
      }
      if (type != null && p.type != type) return false;
      if (authorId != null && p.authorId != authorId) return false;
      return '${p.title ?? ''} ${p.body}'.toLowerCase().contains(search);
    }).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return [for (final p in result.take(limit)) _withCounts(p)];
  }

  @override
  Future<Post?> getPostById(String postId) async {
    final index = _store.posts.indexWhere((p) => p.id == postId);
    return index == -1 ? null : _withCounts(_store.posts[index]);
  }

  @override
  Future<Post> createPost({
    required String hobbyId,
    required PostType type,
    String? title,
    required String body,
    List<String> imagePaths = const [],
  }) async {
    final me = _signedInUser();
    _checkPostText(title, body);
    final id = _store.newId('post');
    final post = Post(
      id: id,
      authorId: me,
      hobbyId: hobbyId,
      type: type,
      title: _clean(title),
      body: body.trim(),
      createdAt: DateTime.now(),
      images: [
        for (var i = 0; i < imagePaths.length; i++)
          PostImage(id: '$id-$i', postId: id, path: imagePaths[i], position: i),
      ],
    );
    _store.posts.add(post);
    return _withCounts(post);
  }

  @override
  Future<Post> updatePost({
    required String postId,
    required PostType type,
    String? title,
    required String body,
  }) async {
    final index = _ownPostIndex(postId);
    _checkPostText(title, body);
    final old = _store.posts[index];
    final updated = Post(
      id: old.id,
      authorId: old.authorId,
      hobbyId: old.hobbyId,
      type: type,
      title: _clean(title),
      body: body.trim(),
      createdAt: old.createdAt,
      images: old.images,
    );
    _store.posts[index] = updated;
    // Like the database trigger: only question posts keep a best answer.
    if (type != PostType.question) _clearBestAnswer(postId);
    return _withCounts(updated);
  }

  @override
  Future<void> deletePost(String postId) async {
    final index = _ownPostIndex(postId);
    _store.posts.removeAt(index);
    _store.comments.removeWhere((c) => c.postId == postId);
    _store.likes.remove(postId);
  }

  @override
  Future<void> likePost(String postId) async {
    final me = _signedInUser();
    _postIndex(postId);
    final likes = _store.likes.putIfAbsent(postId, () => []);
    if (!likes.contains(me)) likes.add(me);
  }

  @override
  Future<void> unlikePost(String postId) async {
    _store.likes[postId]?.remove(_signedInUser());
  }

  @override
  Future<List<Comment>> getComments(String postId) async {
    final result = _store.comments.where((c) => c.postId == postId).toList();
    result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return result;
  }

  @override
  Future<Comment> addComment({
    required String postId,
    required String body,
    String? parentId,
  }) async {
    final me = _signedInUser();
    _postIndex(postId);
    _checkCommentText(body);
    if (parentId != null) {
      // Like the database trigger: replies only to a top-level comment.
      final parentOk = _store.comments.any(
          (c) => c.id == parentId && c.postId == postId && c.parentId == null);
      if (!parentOk) throw CommunityException(CommunityError.invalidReply);
    }
    final comment = Comment(
      id: _store.newId('comment'),
      postId: postId,
      authorId: me,
      parentId: parentId,
      body: body.trim(),
      isBestAnswer: false,
      createdAt: DateTime.now(),
    );
    _store.comments.add(comment);
    return comment;
  }

  @override
  Future<Comment> updateComment({
    required String commentId,
    required String body,
  }) async {
    final index = _ownCommentIndex(commentId);
    _checkCommentText(body);
    final updated = _store.comments[index].copyWith(body: body.trim());
    _store.comments[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteComment(String commentId) async {
    _ownCommentIndex(commentId);
    _store.comments
        .removeWhere((c) => c.id == commentId || c.parentId == commentId);
  }

  @override
  Future<void> markBestAnswer({
    required String commentId,
    bool isBest = true,
  }) async {
    final me = _signedInUser();
    final index = _store.comments.indexWhere((c) => c.id == commentId);
    if (index == -1) throw CommunityException(CommunityError.notFound);
    final comment = _store.comments[index];
    final post = _store.posts[_postIndex(comment.postId)];
    if (post.authorId != me) throw CommunityException(CommunityError.notOwner);
    if (!post.isQuestion) throw CommunityException(CommunityError.notQuestion);
    if (isBest) _clearBestAnswer(post.id);
    _store.comments[index] = comment.copyWith(isBestAnswer: isBest);
  }

  // The mock keeps asset or local file paths, so there is nothing to convert.
  @override
  String getImageUrl(String path) => path;

  // Removes the best-answer mark from every comment on a post.
  void _clearBestAnswer(String postId) {
    for (var i = 0; i < _store.comments.length; i++) {
      final c = _store.comments[i];
      if (c.postId == postId && c.isBestAnswer) {
        _store.comments[i] = c.copyWith(isBestAnswer: false);
      }
    }
  }

  // The signed-in user's id, or an error when nobody is signed in.
  String _signedInUser() {
    final me = _currentUser();
    if (me.isEmpty) throw CommunityException(CommunityError.notSignedIn);
    return me;
  }

  // The index of a post, or an error if it does not exist.
  int _postIndex(String postId) {
    final index = _store.posts.indexWhere((p) => p.id == postId);
    if (index == -1) throw CommunityException(CommunityError.notFound);
    return index;
  }

  // The index of the signed-in user's own post.
  int _ownPostIndex(String postId) {
    final me = _signedInUser();
    final index = _postIndex(postId);
    if (_store.posts[index].authorId != me) {
      throw CommunityException(CommunityError.notOwner);
    }
    return index;
  }

  // The index of the signed-in user's own comment.
  int _ownCommentIndex(String commentId) {
    final me = _signedInUser();
    final index = _store.comments.indexWhere((c) => c.id == commentId);
    if (index == -1) throw CommunityException(CommunityError.notFound);
    if (_store.comments[index].authorId != me) {
      throw CommunityException(CommunityError.notOwner);
    }
    return index;
  }

  // The same limits as the posts table.
  void _checkPostText(String? title, String body) {
    final cleanBody = body.trim();
    if (cleanBody.isEmpty || cleanBody.length > Post.maxBody) {
      throw CommunityException(CommunityError.invalidText);
    }
    if ((_clean(title) ?? '').length > Post.maxTitle) {
      throw CommunityException(CommunityError.invalidText);
    }
  }

  // The same limits as the comments table.
  void _checkCommentText(String body) {
    final clean = body.trim();
    if (clean.isEmpty || clean.length > Comment.maxBody) {
      throw CommunityException(CommunityError.invalidText);
    }
  }

  // An empty title is saved as null.
  String? _clean(String? text) {
    final clean = (text ?? '').trim();
    return clean.isEmpty ? null : clean;
  }
}
