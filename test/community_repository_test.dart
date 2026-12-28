import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/community/data/models/community_exception.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_repository.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_store.dart';
import 'package:hobiverse/features/community/data/repositories/mock_follows_repository.dart';
import 'package:hobiverse/features/community/data/repositories/mock_posts_repository.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/onboarding/data/repositories/mock_user_hobbies_repository.dart';

// Expects [action] to fail with [error].
Future<void> expectError(Future<void> action, CommunityError error) {
  return expectLater(
    action,
    throwsA(isA<CommunityException>().having((e) => e.error, 'error', error)),
  );
}

void main() {
  late MockCommunityStore store;
  late String me;
  late MockPostsRepository posts;
  late MockCommunityRepository communities;
  late MockFollowsRepository follows;

  setUp(() {
    store = MockCommunityStore();
    me = mockFarida;
    posts = MockPostsRepository(store, () => me);
    communities = MockCommunityRepository(
      store,
      MockUserHobbiesRepository(currentUser: () => me),
      () => me,
    );
    follows = MockFollowsRepository(store, () => me);
  });

  group('communities', () {
    test('one community per seeded hobby, searchable in both languages',
        () async {
      expect(await communities.getCommunities(), hasLength(10));
      final crochet = await communities.getCommunities(searchText: 'croch');
      expect(crochet.single.slug, 'crochet');
      final arabic = await communities.getCommunities(searchText: 'الكروشيه');
      expect(arabic.single.slug, 'crochet');
    });

    test('join and leave update membership and counts', () async {
      final before = (await communities.getCommunity('hobby-lego'))!;
      expect(before.isJoined, isFalse);
      await communities.joinCommunity('hobby-lego');
      await communities.joinCommunity('hobby-lego'); // twice does nothing
      final joined = (await communities.getCommunity('hobby-lego'))!;
      expect(joined.isJoined, isTrue);
      expect(joined.memberCount, before.memberCount + 1);
      expect(await communities.getJoinedHobbyIds(), contains('hobby-lego'));
      await communities.leaveCommunity('hobby-lego');
      expect((await communities.getCommunity('hobby-lego'))!.isJoined, isFalse);
    });

    test('unknown community and signed-out user are refused', () async {
      await expectError(
          communities.joinCommunity('hobby-nope'), CommunityError.notFound);
      me = '';
      await expectError(
          communities.joinCommunity('hobby-lego'), CommunityError.notSignedIn);
    });
  });

  group('posts', () {
    test('filters by hobby and type, newest first', () async {
      final questions = await posts.getPosts(type: PostType.question);
      expect(questions.every((p) => p.isQuestion), isTrue);
      final crochet = await posts.getPosts(hobbyIds: ['hobby-crochet']);
      expect(crochet.first.title, 'My finished crochet bag');
      final all = await posts.getPosts(limit: 50);
      for (var i = 1; i < all.length; i++) {
        expect(all[i - 1].createdAt.isAfter(all[i].createdAt), isTrue);
      }
    });

    test('create, edit and delete own post', () async {
      final post = await posts.createPost(
        hobbyId: 'hobby-crochet',
        type: PostType.showcase,
        title: '  ',
        body: 'My finished crochet bag',
        imagePaths: ['a.jpg', 'b.jpg'],
      );
      expect(post.authorId, mockFarida);
      expect(post.title, isNull);
      expect(post.images.map((i) => i.position), [0, 1]);
      final edited = await posts.updatePost(
          postId: post.id, type: PostType.discussion, body: 'Edited');
      expect(edited.body, 'Edited');
      await posts.deletePost(post.id);
      expect(await posts.getPostById(post.id), isNull);
    });

    test('text limits match the database', () async {
      await expectError(
        posts.createPost(
            hobbyId: 'hobby-art', type: PostType.discussion, body: '  '),
        CommunityError.invalidText,
      );
      await expectError(
        posts.createPost(
            hobbyId: 'hobby-art',
            type: PostType.discussion,
            title: 'x' * 201,
            body: 'ok'),
        CommunityError.invalidText,
      );
    });

    test("cannot edit or delete someone else's post", () async {
      // post-1 belongs to Salma.
      await expectError(
        posts.updatePost(postId: 'post-1', type: PostType.showcase, body: 'x'),
        CommunityError.notOwner,
      );
      await expectError(posts.deletePost('post-1'), CommunityError.notOwner);
    });

    test('like and unlike count once per user', () async {
      final before = (await posts.getPostById('post-4'))!;
      await posts.likePost('post-4');
      await posts.likePost('post-4');
      final liked = (await posts.getPostById('post-4'))!;
      expect(liked.likeCount, before.likeCount + 1);
      expect(liked.likedByMe, isTrue);
      await posts.unlikePost('post-4');
      expect((await posts.getPostById('post-4'))!.likedByMe, isFalse);
    });

    test('deleting a post removes its comments and likes', () async {
      me = mockSalma;
      await posts.deletePost('post-1');
      expect(await posts.getComments('post-1'), isEmpty);
      expect(store.likes.containsKey('post-1'), isFalse);
    });
  });

  group('comments', () {
    test('one level of replies only', () async {
      final reply = await posts.addComment(
          postId: 'post-1', body: 'Lovely', parentId: 'comment-1');
      expect(reply.isReply, isTrue);
      // comment-2 is already a reply.
      await expectError(
        posts.addComment(postId: 'post-1', body: 'x', parentId: 'comment-2'),
        CommunityError.invalidReply,
      );
      // comment-3 is on another post.
      await expectError(
        posts.addComment(postId: 'post-1', body: 'x', parentId: 'comment-3'),
        CommunityError.invalidReply,
      );
    });

    test('only the author edits or deletes, and replies go too', () async {
      // comment-1 is Nour's.
      await expectError(
        posts.updateComment(commentId: 'comment-1', body: 'x'),
        CommunityError.notOwner,
      );
      me = mockNour;
      await posts.updateComment(commentId: 'comment-1', body: 'Edited');
      await posts.deleteComment('comment-1');
      final left = await posts.getComments('post-1');
      expect(left.any((c) => c.id == 'comment-2'), isFalse);
    });

    test('comment count follows new comments', () async {
      final before = (await posts.getPostById('post-3'))!.commentCount;
      await posts.addComment(postId: 'post-3', body: 'Thanks!');
      expect((await posts.getPostById('post-3'))!.commentCount, before + 1);
    });
  });

  group('best answer', () {
    test('question author picks one best answer', () async {
      me = mockOmar; // author of the question post-2
      await posts.markBestAnswer(commentId: 'comment-3');
      final comments = await posts.getComments('post-2');
      final best = comments.where((c) => c.isBestAnswer).toList();
      expect(best.single.id, 'comment-3');
      await posts.markBestAnswer(commentId: 'comment-3', isBest: false);
      final after = await posts.getComments('post-2');
      expect(after.any((c) => c.isBestAnswer), isFalse);
    });

    test('others and non-question posts are refused', () async {
      await expectError(posts.markBestAnswer(commentId: 'comment-3'),
          CommunityError.notOwner);
      me = mockSalma; // author of the showcase post-1
      await expectError(posts.markBestAnswer(commentId: 'comment-1'),
          CommunityError.notQuestion);
    });

    test('changing a question to a discussion clears the best answer',
        () async {
      me = mockOmar;
      await posts.updatePost(
          postId: 'post-2', type: PostType.discussion, body: 'Changed');
      final comments = await posts.getComments('post-2');
      expect(comments.any((c) => c.isBestAnswer), isFalse);
    });
  });

  group('follows', () {
    test('follow, count and unfollow', () async {
      final before = await follows.getFollowerIds(mockYoussef);
      await follows.follow(mockYoussef);
      await follows.follow(mockYoussef); // twice does nothing
      expect(await follows.isFollowing(mockYoussef), isTrue);
      expect(await follows.getFollowerIds(mockYoussef),
          hasLength(before.length + 1));
      expect(await follows.getFollowingIds(mockFarida), contains(mockYoussef));
      await follows.unfollow(mockYoussef);
      expect(await follows.isFollowing(mockYoussef), isFalse);
    });

    test('cannot follow yourself', () async {
      await expectError(follows.follow(mockFarida), CommunityError.selfFollow);
    });
  });
}
