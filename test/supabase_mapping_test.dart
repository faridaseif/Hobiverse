// Checks how M2's Supabase repositories read rows and errors.
// These parts run without a network or a Supabase project.
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/community/data/models/community_exception.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_community_helpers.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_community_repository.dart';
import 'package:hobiverse/features/community/data/repositories/supabase_posts_repository.dart';
import 'package:hobiverse/features/events/data/models/event_exception.dart';
import 'package:hobiverse/features/events/data/repositories/supabase_events_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A database error with [code] and [message].
PostgrestException dbError(String code, [String message = '']) =>
    PostgrestException(message: message, code: code);

/// The error kind inside a CommunityException.
CommunityError? communityKind(Object error) =>
    error is CommunityException ? error.error : null;

/// The error kind inside an EventException.
EventError? eventKind(Object error) =>
    error is EventException ? error.error : null;

void main() {
  test('a post row with embedded counts and photos', () {
    final post = SupabasePostsRepository.postFromRow({
      'id': 'p1',
      'author_id': 'u1',
      'hobby_id': 'h1',
      'type': 'question',
      'title': null,
      'body': 'Which lens?',
      'created_at': '2026-12-17T10:00:00+00:00',
      'post_images': [
        {'id': 'i2', 'post_id': 'p1', 'path': 'u1/p1/b.jpg', 'position': 1},
        {'id': 'i1', 'post_id': 'p1', 'path': 'u1/p1/a.jpg', 'position': 0},
      ],
      'post_likes': [
        {'count': 3},
      ],
      'comments': [
        {'count': 2},
      ],
    }, {
      'p1'
    });
    expect(post.type, PostType.question);
    expect(post.likeCount, 3);
    expect(post.commentCount, 2);
    expect(post.likedByMe, isTrue);
    expect(
        [for (final i in post.images) i.path], ['u1/p1/a.jpg', 'u1/p1/b.jpg']);
  });

  test('embedded counts default to 0', () {
    expect(embeddedCount(null), 0);
    expect(embeddedCount([]), 0);
    expect(
        embeddedCount([
          {'count': 7},
        ]),
        7);
  });

  test('communities count posts and members per hobby', () {
    final communities = SupabaseCommunityRepository.communitiesFromRows(
      [
        {'id': 'h1', 'slug': 'art', 'name_en': 'Art', 'name_ar': 'فن'},
        {'id': 'h2', 'slug': 'lego', 'name_en': 'LEGO', 'name_ar': 'ليجو'},
      ],
      [
        {'hobby_id': 'h1', 'author_id': 'u1'},
        {'hobby_id': 'h1', 'author_id': 'u1'},
        {'hobby_id': 'h1', 'author_id': 'u2'},
      ],
      {'h2'},
      'me',
    );
    expect(communities[0].postCount, 3);
    expect(communities[0].memberCount, 2); // u1 counted once
    expect(communities[0].isJoined, isFalse);
    expect(communities[1].postCount, 0);
    expect(communities[1].memberCount, 1); // you joined it
    expect(communities[1].isJoined, isTrue);
  });

  test('an event row shows local time and RSVP counts', () {
    final event = SupabaseEventsRepository.eventFromRow({
      'id': 'e1',
      'organizer_id': 'u1',
      'hobby_id': 'h1',
      'type': 'meetup',
      'title': 'Photo walk',
      'description': '',
      'image_path': null,
      'governorate_id': 1,
      'venue': 'Al-Muizz Street',
      'lat': 30.05,
      'lng': 31.26,
      'starts_at': '2026-12-20T14:00:00+00:00',
      'ends_at': null,
      'capacity': 2,
      'price': 0,
      'created_at': '2026-12-17T10:00:00+00:00',
      'event_rsvps': [
        {'count': 2},
      ],
    }, {});
    expect(event.goingCount, 2);
    expect(event.isFull, isTrue);
    expect(event.isGoing, isFalse);
    expect(event.startsAt.isUtc, isFalse);
    expect(event.startsAt, DateTime.utc(2026, 12, 20, 14).toLocal());
    expect(event.lat, 30.05);
  });

  test('database errors become community errors', () {
    expect(communityKind(communityError(dbError('42501'))),
        CommunityError.notOwner);
    expect(communityKind(communityError(dbError('23514'))),
        CommunityError.invalidText);
    expect(communityKind(communityError(dbError('23503'))),
        CommunityError.notFound);
    expect(communityKind(communityError(dbError('23505'))),
        CommunityError.alreadyReported);
    expect(
      communityKind(communityError(dbError(
          'P0001', 'Replies must be to a top-level comment on the same post'))),
      CommunityError.invalidReply,
    );
    expect(
      communityKind(communityError(
          dbError('P0001', 'Only question posts have a best answer'))),
      CommunityError.notQuestion,
    );
    // Anything else (e.g. no network) is passed on as it is.
    final other = Exception('offline');
    expect(communityError(other), same(other));
    expect(isDuplicate(dbError('23505')), isTrue);
    expect(isDuplicate(dbError('42501')), isFalse);
  });

  test('database errors become event errors', () {
    expect(
      eventKind(SupabaseEventsRepository.eventError(
          dbError('P0001', 'This event is full'))),
      EventError.full,
    );
    expect(eventKind(SupabaseEventsRepository.eventError(dbError('42501'))),
        EventError.notOwner);
    expect(eventKind(SupabaseEventsRepository.eventError(dbError('23514'))),
        EventError.invalid);
    expect(eventKind(SupabaseEventsRepository.eventError(dbError('23503'))),
        EventError.notFound);
  });

  test('search text cannot break the filter', () {
    expect(cleanSearch('  lens, (cheap)%* '), 'lens   cheap');
    expect(cleanSearch(null), '');
  });
}
