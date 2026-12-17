import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/community/data/models/comment.dart';
import 'package:hobiverse/features/community/data/models/community.dart';
import 'package:hobiverse/features/community/data/models/follow.dart';
import 'package:hobiverse/features/community/data/models/post.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_data.dart';

void main() {
  test('posts and comments survive toMap and fromMap', () {
    for (final post in mockPosts()) {
      expect(Post.fromMap(post.toMap()).toMap(), post.toMap());
    }
    for (final comment in mockComments()) {
      expect(Comment.fromMap(comment.toMap()).toMap(), comment.toMap());
    }
    for (final follow in mockFollows()) {
      expect(Follow.fromMap(follow.toMap()).toMap(), follow.toMap());
    }
  });

  test('post reads a Supabase row with photos and counts', () {
    final post = Post.fromMap({
      'id': 'p1',
      'author_id': 'u1',
      'hobby_id': 'h1',
      'type': 'question',
      'title': null,
      'body': 'Hi',
      'created_at': '2026-12-01T10:00:00.000Z',
      'post_images': [
        {'id': 'i2', 'post_id': 'p1', 'path': 'u1/b.jpg', 'position': 1},
        {'id': 'i1', 'post_id': 'p1', 'path': 'u1/a.jpg', 'position': 0},
      ],
      'like_count': 3,
    });
    expect(post.type, PostType.question);
    expect(post.isQuestion, isTrue);
    expect(post.images.first.path, 'u1/a.jpg');
    expect(post.likeCount, 3);
    expect(post.commentCount, 0);
    // Counts and photos are not columns of the posts table.
    expect(post.toMap().containsKey('like_count'), isFalse);
    expect(post.toMap().containsKey('post_images'), isFalse);
  });

  test('community reads a hobbies row and picks the name by language', () {
    final community = Community.fromMap({
      'id': 'h1',
      'slug': 'crochet',
      'name_en': 'Crochet',
      'name_ar': 'الكروشيه',
    });
    expect(community.memberCount, 0);
    expect(community.isJoined, isFalse);
    expect(community.name('ar'), 'الكروشيه');
    expect(community.name('en'), 'Crochet');
    expect(Community.fromMap(community.toMap()).toMap(), community.toMap());
  });
}
