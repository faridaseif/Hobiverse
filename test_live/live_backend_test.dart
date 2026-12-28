// Tests the app's real repositories against the Supabase project in .env:
//
//   flutter test --no-pub test_live
//
// It signs in as tester1 and tester2 (and Farida as an outsider) with the
// password in .env.seed, creates its own records, checks each change from the
// other account, and deletes them again. It is not part of "flutter test".
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/auth/data/repositories/auth_repository.dart';
import 'package:hobiverse/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:hobiverse/features/chat/data/models/message.dart';
import 'package:hobiverse/features/chat/data/repositories/supabase_chat_repository.dart';
import 'package:hobiverse/features/community/data/models/community_exception.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_community_repository.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_follows_repository.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_posts_repository.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_reports_repository.dart';
import 'package:hobiverse/features/discovery/data/repositories/supabase_hobbies_repository.dart';
import 'package:hobiverse/features/events/data/models/event_exception.dart';
import 'package:hobiverse/features/events/data/repositories/supabase_events_repository.dart';
import 'package:hobiverse/features/location/data/repositories/supabase_location_repository.dart';
import 'package:hobiverse/features/marketplace/data/models/listing.dart';
import 'package:hobiverse/features/marketplace/data/repositories/supabase_marketplace_repository.dart';
import 'package:hobiverse/features/notifications/data/models/app_notification.dart';
import 'package:hobiverse/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:hobiverse/features/onboarding/data/repositories/supabase_user_hobbies_repository.dart';
import 'package:hobiverse/features/profile/data/repositories/supabase_profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../tool/seed/seed_api.dart' show readEnv;

/// One signed-in person with the app's repositories.
class Person {
  Person(this.db);
  final SupabaseClient db;
  String get id => db.auth.currentUser!.id;
  late final market = SupabaseMarketplaceRepository(db);
  late final chat = SupabaseChatRepository(db);
  late final posts = SupabasePostsRepository(db);
  late final hobbies = SupabaseUserHobbiesRepository(db);
  late final clubs = SupabaseCommunityRepository(db, hobbies);
  late final follows = SupabaseFollowsRepository(db);
  late final reports = SupabaseReportsRepository(db);
  late final events = SupabaseEventsRepository(db);
  late final profiles = SupabaseProfileRepository(db);
  late final notes = SupabaseNotificationsRepository(db);

  /// The unread and read notifications of one [type] about [entity].
  Future<List<AppNotification>> about(
      NotificationType type, String? entity) async {
    return [
      for (final n in await notes.getNotifications())
        if (n.type == type && (entity == null || n.entityId == entity)) n,
    ];
  }
}

const photo = 'assets/images/listings/canon.jpg';
const photo2 = 'assets/images/listings/guitar.jpg';

Matcher communityError(CommunityError e) =>
    throwsA(isA<CommunityException>().having((x) => x.error, 'error', e));
Matcher eventError(EventError e) =>
    throwsA(isA<EventException>().having((x) => x.error, 'error', e));
final refused = throwsA(isA<PostgrestException>());

Future<int> httpStatus(String url) async {
  final request = await HttpClient().getUrl(Uri.parse(url));
  final response = await request.close();
  await response.drain<void>();
  return response.statusCode;
}

void main() {
  HttpOverrides.global = null; // flutter test blocks the network otherwise
  final env = {...readEnv('.env'), ...readEnv('.env.seed')};
  late Person a, b, outsider;
  late SupabaseClient visitor;
  late String art, crochet;

  SupabaseClient client() => SupabaseClient(
        env['SUPABASE_URL']!,
        env['SUPABASE_PUBLISHABLE_KEY']!,
        authOptions:
            const AuthClientOptions(authFlowType: AuthFlowType.implicit),
      );
  Future<Person> signIn(String name) async {
    final db = client();
    await db.auth.signInWithPassword(
        email: '$name@hobiverse.test', password: env['SEED_USER_PASSWORD']!);
    return Person(db);
  }

  Listing listing(ListingType type, String title, {double? price}) => Listing(
        id: '',
        sellerId: '',
        hobbyId: art,
        type: type,
        condition: ListingCondition.likeNew,
        status: ListingStatus.active,
        title: title,
        description: 'Live test record',
        price: price,
        swapFor: type == ListingType.swap ? 'Anything' : null,
        governorateId: 1,
        lat: null,
        lng: null,
        createdAt: DateTime.now(),
      );

  setUpAll(() async {
    a = await signIn('tester1');
    b = await signIn('tester2');
    outsider = await signIn('farida');
    visitor = client();
    final all = await SupabaseHobbiesRepository(visitor).getHobbies();
    art = all.firstWhere((h) => h.slug == 'art').id;
    crochet = all.firstWhere((h) => h.slug == 'crochet').id;
  });

  tearDownAll(() async {
    for (final person in [a, b]) {
      await person.db.from('notifications').delete().eq('user_id', person.id);
    }
    for (final db in [a.db, b.db, outsider.db, visitor]) {
      await db.dispose();
    }
  });

  test('visitors read only hobbies and governorates', () async {
    final places = SupabaseLocationRepository(visitor);
    final all = await places.getGovernorates();
    expect([all.length, all.first.id, all.last.id], [27, 1, 27]);
    for (final table in [
      'profiles', 'listings', 'posts', 'events', 'messages', //
      'notifications', 'offers', 'reports',
    ]) {
      await expectLater(visitor.from(table).select().limit(1), refused,
          reason: table);
    }
  });

  test('wrong password is refused', () async {
    await expectLater(
      client().auth.signInWithPassword(
          email: 'tester1@hobiverse.test', password: 'not-the-password'),
      throwsA(isA<AuthException>()),
    );
  });

  test('profile: edit, taken username, avatar, not someone else\'s', () async {
    final old = (await a.profiles.getProfile(a.id))!;
    final url = await a.profiles.uploadAvatar(a.id, photo);
    await a.profiles.updateProfile(
        old.copyWith(bio: 'Live test bio', governorateId: 2, avatarUrl: url));
    final seen = (await b.profiles.getProfile(a.id))!;
    expect([seen.bio, seen.governorateId], ['Live test bio', 2]);
    expect(await httpStatus(seen.avatarUrl!), 200);
    await expectLater(
        a.profiles.updateProfile(old.copyWith(username: 'farida')),
        throwsA(predicate((e) => '$e'.contains('taken'))));
    final changed = await b.db
        .from('profiles')
        .update({'bio': 'hacked'})
        .eq('id', a.id)
        .select();
    expect(changed, isEmpty);
    await a.profiles.updateProfile(old);
    await a.db.storage
        .from('avatars')
        .remove([Uri.parse(url).pathSegments.skip(5).join('/')]);
  });

  test('communities: join beside seeded members, leave', () async {
    final before = (await b.clubs.getCommunity(crochet))!;
    await a.clubs.joinCommunity(crochet);
    final after = (await b.clubs.getCommunity(crochet))!;
    expect(after.memberCount, before.memberCount + 1);
    expect(
        await b.clubs.getMemberIds(crochet), containsAll([a.id, outsider.id]));
    expect(await a.clubs.getJoinedHobbyIds(), contains(crochet));
    await expectLater(
        b.db.from('user_hobbies').insert({'user_id': a.id, 'hobby_id': art}),
        refused);
    await a.clubs.leaveCommunity(crochet);
    expect(
        (await b.clubs.getCommunity(crochet))!.memberCount, before.memberCount);
  });

  test('posts: photos, likes, comments, replies, best answer, rules', () async {
    final post = await a.posts.createPost(
        hobbyId: crochet,
        type: PostType.question,
        title: 'Live test question',
        body: 'Which hook?',
        imagePaths: [photo, photo2]);
    addTearDown(() async {
      try {
        await a.posts.deletePost(post.id);
      } catch (_) {}
    });
    // B sees it at the top, together with the seeded posts.
    final list = await b.posts.getPosts(hobbyIds: [crochet]);
    expect(list.first.id, post.id);
    expect(
        [for (final p in list) p.title], contains('My finished crochet bag'));
    expect(list.first.images.length, 2);
    for (final image in list.first.images) {
      expect(await httpStatus(b.posts.getImageUrl(image.path)), 200);
    }
    await b.posts.likePost(post.id);
    await b.posts.likePost(post.id); // twice is once
    final comment = await b.posts.addComment(postId: post.id, body: '4 mm');
    final reply = await a.posts
        .addComment(postId: post.id, body: 'Thanks', parentId: comment.id);
    await expectLater(
        b.posts.addComment(postId: post.id, body: 'deeper', parentId: reply.id),
        communityError(CommunityError.invalidReply));
    var seen = (await a.posts.getPostById(post.id))!;
    expect([seen.likeCount, seen.commentCount, seen.likedByMe], [1, 2, false]);
    expect((await b.posts.getPostById(post.id))!.likedByMe, true);
    await expectLater(b.posts.markBestAnswer(commentId: comment.id),
        communityError(CommunityError.notOwner));
    expect([for (final c in await b.posts.getComments(post.id)) c.id],
        [comment.id, reply.id]);
    await a.posts.markBestAnswer(commentId: comment.id);
    expect(
        (await b.posts.getComments(post.id))
            .firstWhere((c) => c.id == comment.id)
            .isBestAnswer,
        true);
    await b.posts.updateComment(commentId: comment.id, body: '5 mm');
    await expectLater(a.posts.updateComment(commentId: comment.id, body: 'x'),
        communityError(CommunityError.notOwner));
    await expectLater(
        b.posts.updatePost(
            postId: post.id, type: PostType.question, body: 'hacked'),
        communityError(CommunityError.notOwner));
    await expectLater(
        b.posts.deletePost(post.id), communityError(CommunityError.notOwner));
    await expectLater(
        b.db.from('posts').insert({
          'author_id': a.id,
          'hobby_id': crochet,
          'body': 'forged',
        }),
        refused);
    await a.posts
        .updatePost(postId: post.id, type: PostType.discussion, body: 'Edited');
    seen = (await b.posts.getPostById(post.id))!;
    expect(seen.body, 'Edited');
    expect(
        (await b.posts.getComments(post.id)).any((c) => c.isBestAnswer), false);
    expect((await a.about(NotificationType.like, post.id)).length, 1);
    expect((await a.about(NotificationType.comment, post.id)).length, 1);
    expect((await b.about(NotificationType.comment, post.id)).length, 1);
    await b.posts.unlikePost(post.id);
    await b.posts.deleteComment(comment.id); // and its reply
    expect((await a.posts.getPostById(post.id))!.commentCount, 0);
    await a.posts.deletePost(post.id);
    expect(await b.posts.getPostById(post.id), null);
    expect(await b.db.from('post_images').select().eq('post_id', post.id),
        isEmpty);
  });

  test('follows and reports', () async {
    await expectLater(
        a.follows.follow(a.id), communityError(CommunityError.selfFollow));
    await a.follows.follow(b.id);
    expect(await b.follows.getFollowerIds(b.id), [a.id]);
    expect(await a.follows.isFollowing(b.id), true);
    expect(await b.about(NotificationType.follow, null), isNotEmpty);
    await a.follows.unfollow(b.id);
    expect(await b.follows.getFollowerIds(b.id), isEmpty);
    // A report can't be deleted by users, so this one is refused on purpose.
    await expectLater(
        a.db.from('reports').insert({
          'reporter_id': b.id,
          'target_type': 'profile',
          'target_id': b.id,
          'reason': 'other',
        }),
        refused);
    expect(await outsider.db.from('reports').select(), isEmpty);
  });

  test('events: photo, RSVP, full, edit, cancel, rules', () async {
    final start = DateTime.now().add(const Duration(days: 20));
    final event = await a.events.createEvent(
        hobbyId: art,
        type: EventType.meetup,
        title: 'Live test meetup',
        governorateId: 1,
        venue: 'Zamalek',
        startsAt: start,
        endsAt: start.add(const Duration(hours: 2)),
        capacity: 1,
        imagePath: photo);
    addTearDown(() async {
      try {
        await a.events.deleteEvent(event.id);
      } catch (_) {}
    });
    final upcoming = await b.events.getUpcoming();
    expect([for (final e in upcoming) e.title],
        containsAll(['Live test meetup', 'Sourdough basics']));
    // Soonest first, so a short list never misses the next event.
    final dates = [for (final e in upcoming) e.startsAt];
    expect(dates, [...dates]..sort());
    expect((await b.events.getUpcoming(limit: 1)).single.id, upcoming.first.id);
    expect(event.startsAt.difference(start).inSeconds, 0);
    expect(await httpStatus(b.events.getImageUrl(event.imagePath!)), 200);
    await b.events.rsvp(event.id);
    expect(await a.events.getAttendeeIds(event.id), [b.id]);
    await expectLater(
        outsider.events.rsvp(event.id), eventError(EventError.full));
    expect((await a.about(NotificationType.rsvp, event.id)).length, 1);
    Future<void> edit(Person who, {String? newPhoto}) =>
        who.events.updateEvent(event.id,
            hobbyId: art,
            type: EventType.workshop,
            title: 'Live test workshop',
            governorateId: 3,
            venue: 'Smouha',
            startsAt: start,
            capacity: 5,
            price: 50,
            newImagePath: newPhoto);
    await expectLater(edit(b), eventError(EventError.notOwner));
    await expectLater(
        edit(b, newPhoto: photo2), eventError(EventError.notOwner));
    await edit(a, newPhoto: photo2);
    final seen = (await b.events.getEventById(event.id))!;
    expect([seen.title, seen.capacity, seen.governorateId, seen.isGoing],
        ['Live test workshop', 5, 3, true]);
    expect(seen.endsAt, null);
    expect(seen.imagePath, isNot(event.imagePath));
    expect(await httpStatus(b.events.getImageUrl(seen.imagePath!)), 200);
    final left =
        await a.db.storage.from('post-images').list(path: '${a.id}/events');
    expect(left.length, 1, reason: 'the replaced photo is deleted');
    await b.events.cancelRsvp(event.id);
    expect(await a.events.getAttendeeIds(event.id), isEmpty);
    await expectLater(
        b.events.deleteEvent(event.id), eventError(EventError.notOwner));
    await a.events.deleteEvent(event.id);
    expect(await b.events.getEventById(event.id), null);
  });

  test('sale: photos, search, save, offer, accept, complete, review', () async {
    var item = await a.market.createListing(
        listing(ListingType.sell, 'Live test easel', price: 500));
    addTearDown(() async {
      try {
        await a.market.deleteListing(item.id);
      } catch (_) {}
    });
    final image = await a.market.uploadListingImage(item.id, photo);
    expect(await httpStatus(b.market.getImageUrl(image.path)), 200);
    await expectLater(
        b.market.uploadListingImage(item.id, photo), throwsException);
    final all = await b.market.getListings(limit: 50);
    expect([for (final l in all) l.title],
        containsAll(['Live test easel', 'Pothos cuttings']));
    expect((await b.market.getListings(searchText: 'test easel')).single.id,
        item.id);
    expect(await b.market.getListings(searchText: 'test easel', maxPrice: 499),
        isEmpty);
    // Pages of 5 cover everything once.
    final paged = <String>[];
    for (var at = 0;; at += 5) {
      final page = await b.market.getListings(limit: 5, offset: at);
      paged.addAll([for (final l in page) l.id]);
      if (page.length < 5) break;
    }
    expect(paged, [for (final l in all) l.id]);

    expect(await b.market.toggleSaved(item.id), true);
    expect((await b.market.getSavedListings()).single.id, item.id);
    expect(await a.db.from('saved_listings').select(), isEmpty);
    expect(await b.market.toggleSaved(item.id), false);

    await expectLater(
        a.market.sendOffer(listingId: item.id, type: OfferType.buy),
        throwsException);
    final offer = await b.market
        .sendOffer(listingId: item.id, type: OfferType.buy, message: '450?');
    await expectLater(
        b.market.sendOffer(listingId: item.id, type: OfferType.buy),
        throwsA(predicate((e) => '$e'.contains('already'))));
    expect(
        await outsider.db.from('offers').select().eq('id', offer.id), isEmpty);
    await expectLater(b.market.respondToOffer(offer.id, OfferStatus.accepted),
        throwsException);
    expect((await a.about(NotificationType.swapOffer, offer.id)).length, 1);
    await a.market.respondToOffer(offer.id, OfferStatus.accepted);
    item = (await b.market.getListingById(item.id))!;
    expect([item.status, item.buyerId], [ListingStatus.reserved, b.id]);
    expect((await b.about(NotificationType.swapOffer, offer.id)).length, 1);
    await expectLater(
        b.market.addReview(revieweeId: a.id, listingId: item.id, rating: 5),
        throwsException);
    await expectLater(b.market.completeOffer(offer.id), throwsException);
    await a.market.completeOffer(offer.id);
    expect((await b.market.getMyPurchases()).single.status, ListingStatus.sold);
    final review = await b.market.addReview(
        revieweeId: a.id, listingId: item.id, rating: 5, comment: 'Great');
    await a.market.addReview(revieweeId: b.id, listingId: item.id, rating: 4);
    await expectLater(
        b.market.addReview(revieweeId: a.id, listingId: item.id, rating: 1),
        throwsA(predicate((e) => '$e'.contains('already'))));
    await expectLater(
        outsider.market
            .addReview(revieweeId: a.id, listingId: item.id, rating: 1),
        throwsException);
    expect(
        (await outsider.market.getReviewsForUser(a.id)).single.id, review.id);
    expect((await a.about(NotificationType.review, review.id)).length, 1);
    await b.db.from('reviews').delete().eq('reviewer_id', b.id);
    await a.db.from('reviews').delete().eq('reviewer_id', a.id);
    await expectLater(b.market.deleteListing(item.id), throwsException);
    await a.market.deleteListing(item.id);
    expect(await b.market.getListingById(item.id), null);
  });

  test('swap and giveaway', () async {
    final mine =
        await a.market.createListing(listing(ListingType.swap, 'Live swap A'));
    final theirs =
        await b.market.createListing(listing(ListingType.swap, 'Live swap B'));
    final free = await a.market
        .createListing(listing(ListingType.giveaway, 'Live giveaway'));
    addTearDown(() async {
      await a.market.deleteListing(mine.id);
      await a.market.deleteListing(free.id);
      await b.market.deleteListing(theirs.id);
    });
    expect(free.price, 0);
    final swap = await b.market.sendOffer(
        listingId: mine.id, type: OfferType.swap, offeredListingId: theirs.id);
    await a.market.respondToOffer(swap.id, OfferStatus.accepted);
    expect((await a.market.getListingById(theirs.id))!.buyerId, a.id);
    await b.market.completeOffer(swap.id); // either person may
    expect(
        (await a.market.getListingById(mine.id))!.status, ListingStatus.sold);
    expect(
        (await a.market.getListingById(theirs.id))!.status, ListingStatus.sold);
    final request =
        await b.market.sendOffer(listingId: free.id, type: OfferType.free);
    await b.market.respondToOffer(request.id, OfferStatus.cancelled);
    final again =
        await b.market.sendOffer(listingId: free.id, type: OfferType.free);
    await a.market.respondToOffer(again.id, OfferStatus.declined);
    final edited = await a.market.updateListing(
        Listing.fromMap({...free.toMap(), 'title': 'Live giveaway, edited'}));
    expect(edited.title, 'Live giveaway, edited');
    await expectLater(b.market.updateListing(edited), throwsException);
  });

  test('chat: live messages, photo, unread, privacy', () async {
    final id = await a.chat.openConversation(b.id);
    expect(await b.chat.openConversation(a.id), id);
    final live = Completer<Message>();
    final note = Completer<AppNotification>();
    final messages = b.chat.watchNewMessages(id).listen((m) {
      if (!live.isCompleted) live.complete(m);
    });
    final notes = b.notes.watchNew().listen((n) {
      if (!note.isCompleted) note.complete(n);
    });
    final eavesdrop = <Message>[];
    final spy = outsider.chat.watchNewMessages(id).listen(eavesdrop.add);
    await Future<void>.delayed(const Duration(seconds: 5)); // to subscribe
    final sent = await a.chat.sendMessage(id, 'Live hello');
    expect(
        (await live.future.timeout(const Duration(seconds: 15))).id, sent.id);
    final n = await note.future.timeout(const Duration(seconds: 15));
    expect([n.type, n.entityId], [NotificationType.message, id]);
    expect((await b.chat.getConversations()).first.isUnread, true);
    await b.chat.markRead(id);
    expect((await b.chat.getConversations()).first.isUnread, false);

    final picture = await a.chat.sendPhoto(id, photo);
    expect([for (final m in await b.chat.getMessages(id)) m.id],
        [sent.id, picture.id]);
    final row = (await b.chat.getConversations()).first;
    expect([row.lastIsPhoto, row.isUnread], [true, true]);
    expect(
        await httpStatus(await b.chat.getPhotoLink(picture.imagePath!)), 200);
    await expectLater(outsider.chat.getPhotoLink(picture.imagePath!),
        throwsA(isA<StorageException>()));
    final public =
        b.db.storage.from('chat-images').getPublicUrl(picture.imagePath!);
    expect(await httpStatus(public), isNot(200));

    expect(await outsider.chat.getMessages(id), isEmpty);
    await expectLater(outsider.chat.sendMessage(id, 'Hi'), throwsException);
    expect(eavesdrop, isEmpty, reason: 'realtime is private too');
    await expectLater(
        b.db.from('messages').insert({
          'conversation_id': id,
          'sender_id': a.id,
          'body': 'forged',
        }),
        refused);
    await messages.cancel();
    await notes.cancel();
    await spy.cancel();
    await a.db.storage.from('chat-images').remove([picture.imagePath!]);
    await a.db.from('messages').delete().eq('conversation_id', id);
  });

  test('notifications: read, delete, private, never made by the app', () async {
    await a.follows.follow(b.id);
    await a.follows.unfollow(b.id);
    final mine = await b.notes.getNotifications();
    expect(mine, isNotEmpty);
    await b.notes.markRead(mine.first.id);
    await b.notes.markAllRead();
    expect((await b.notes.getNotifications()).every((n) => n.isRead), true);
    expect(
        await a.db.from('notifications').select().eq('user_id', b.id), isEmpty);
    await expectLater(
        a.db
            .from('notifications')
            .insert({'user_id': b.id, 'actor_id': a.id, 'type': 'like'}),
        refused);
    await b.notes.delete(mine.first.id);
    expect((await b.notes.getNotifications()).any((n) => n.id == mine.first.id),
        false);
  });

  test('uploads: only images, only your own folder', () async {
    final text = File('${Directory.systemTemp.path}/hobiverse_live.jpg')
      ..writeAsStringSync('this is not a photo');
    await expectLater(
        a.profiles.uploadAvatar(a.id, text.path), throwsException);
    text.deleteSync();
    final bytes = File(photo).readAsBytesSync();
    await expectLater(
        b.db.storage
            .from('listing-images')
            .uploadBinary('${a.id}/x.jpg', bytes),
        throwsA(isA<StorageException>()));
  });

  test('sessions: switch account, renew, end, and a used email', () async {
    final db = client();
    final auth = SupabaseAuthRepository(db);
    final password = env['SEED_USER_PASSWORD']!;
    await auth.signIn(email: 'tester1@hobiverse.test', password: password);
    expect(auth.currentUserId, a.id);
    await auth.signOut();
    expect(auth.currentUserId, isNull);
    await auth.signIn(email: 'tester2@hobiverse.test', password: password);
    expect(auth.currentUserId, b.id);
    expect((await db.from('profiles').select('id').eq('id', b.id)).length, 1);

    // Renewing keeps the account and gives a new token.
    final oldToken = db.auth.currentSession!.refreshToken;
    await db.auth.refreshSession();
    expect(auth.currentUserId, b.id);
    expect(db.auth.currentSession!.refreshToken, isNot(oldToken));

    // A token the server does not know ends the session and says why.
    await expectLater(
        db.auth.refreshSession('not-a-token'), throwsA(isA<AuthException>()));
    await pumpEventQueue();
    expect(auth.currentUserId, isNull);
    expect(auth.notice, AuthNotice.sessionExpired);

    // tester1's email is confirmed, so this sends no email and adds nothing.
    await expectLater(
      auth.signUp(
        email: 'tester1@hobiverse.test',
        password: password,
        username: 'tester1',
        fullName: 'Tester One',
      ),
      throwsA(predicate((e) => '$e'.contains('already has an account'))),
    );
    expect(auth.currentUserId, isNull);
    auth.dispose();
    await db.dispose();
  });

  test('a new sign-in still sees everything; signing out ends it', () async {
    final post = await a.posts.createPost(
        hobbyId: art, type: PostType.discussion, body: 'Still here?');
    final again = await signIn('tester1');
    expect((await again.posts.getPostById(post.id))!.body, 'Still here?');
    await again.posts.deletePost(post.id);
    await again.db.auth.signOut(scope: SignOutScope.local);
    await expectLater(again.db.from('posts').select().limit(1), refused);
    await again.db.dispose();
  });
}
