// Turns the app's sample data (the mock repositories) into database rows.
import 'package:hobiverse/features/chat/data/repositories/mock_chat_repository.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_data.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_data.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/onboarding/data/repositories/mock_user_hobbies_repository.dart';
import 'package:hobiverse/features/profile/data/models/profile.dart';
import 'package:hobiverse/features/profile/data/repositories/mock_profile_repository.dart';

/// One row of a table.
typedef Row = Map<String, dynamic>;

/// One photo to upload: a file in assets/ and where it goes in storage.
class SeedPhoto {
  /// Creates a photo upload.
  SeedPhoto(this.file, this.bucket, this.path);
  final String file;
  final String bucket;
  final String path;
}

/// The same database id every time for the same sample id, so running the seed
/// twice finds the rows it already made.
String seedId(String name) {
  final hex = StringBuffer();
  for (var part = 0; part < 4; part++) {
    var hash = 0x811c9dc5; // FNV-1a, 32 bits
    for (final unit in 'hobiverse/$part/$name'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    hex.write(hash.toRadixString(16).padLeft(8, '0'));
  }
  final h = hex.toString();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-8${h.substring(13, 16)}-'
      'a${h.substring(17, 20)}-${h.substring(20)}';
}

/// Every sample row, ready to insert. Users, hobbies and governorates keep
/// the ids they have in the database.
class SeedRows {
  /// [users] and [hobbies] map sample ids to database ids; [governorates]
  /// maps the English name to its id.
  SeedRows(this.users, this.hobbies, this.governorates);
  final Map<String, String> users;
  final Map<String, String> hobbies;
  final Map<String, int> governorates;
  final now = DateTime.now();

  /// Photos to upload, filled in by [listingImages], [postImages], [events].
  final photos = <SeedPhoto>[];

  /// The sample users' profiles.
  static Future<List<Profile>> profiles() async {
    final repository = MockProfileRepository();
    return [
      for (final id in mockSellerNames.keys) (await repository.getProfile(id))!,
    ];
  }

  // The database id for a sample id.
  String _id(String id) => users[id] ?? hobbies[id] ?? seedId(id);

  /// The database id of the governorate with this sample id.
  int? place(int? sampleId) {
    if (sampleId == null) return null;
    final name = mockGovernorates()[sampleId - 1].nameEn;
    return governorates[name] ?? (throw Exception('No governorate "$name"'));
  }

  // A model's map with database ids and UTC dates.
  Row _row(Row map) {
    final row = Row.of(map);
    for (final key in map.keys) {
      final value = map[key];
      if (value is! String) continue;
      if (key == 'id' || key.endsWith('_id')) row[key] = _id(value);
      if (key.endsWith('_at')) row[key] = _utc(DateTime.parse(value));
    }
    if (map['governorate_id'] != null) {
      row['governorate_id'] = place(map['governorate_id'] as int);
    }
    return row;
  }

  String _utc(DateTime time) => time.toUtc().toIso8601String();

  // A photo in the owner's folder, as the app itself would save it.
  String _photo(String file, String bucket, String owner, String name) {
    final path = '${_id(owner)}/$name.jpg';
    photos.add(SeedPhoto(file, bucket, path));
    return path;
  }

  /// Who joined which community.
  Future<List<Row>> memberships() async {
    final members = await MockUserHobbiesRepository().getMembersByHobby();
    return [
      for (final hobby in members.keys)
        for (final user in members[hobby]!)
          {'user_id': _id(user), 'hobby_id': _id(hobby)},
    ];
  }

  /// Listings start active; [completeDeal] sells the sold one by the rules.
  List<Row> listings() => [
        for (final listing in mockListings())
          _row(listing.toMap())
            ..['status'] = 'active'
            ..remove('buyer_id'),
      ];

  /// One photo per listing.
  List<Row> listingImages() => [
        for (final listing in mockListings())
          for (final image in listing.images)
            {
              'id': _id(image.id),
              'listing_id': _id(listing.id),
              'path': _photo(image.path, 'listing-images', listing.sellerId,
                  '${_id(listing.id)}/sample'),
              'position': image.position,
            },
      ];

  /// The two sample offers, plus the one that makes the sold listing valid.
  List<Row> offers() => [
        for (final offer in mockOffers()) _row(offer.toMap()),
        for (final sold in _sold())
          {
            'id': seedId('offer-${sold['id']}'),
            'listing_id': sold['id'],
            'type': 'buy',
            'offerer_id': sold['buyer_id'],
            'offered_listing_id': null,
            'message': null,
            'status': 'pending',
            'created_at': _utc(DateTime(2026, 11, 23)),
          },
      ];

  List<Row> _sold() => [
        for (final listing in mockListings())
          if (listing.buyerId != null) _row(listing.toMap()),
      ];

  /// (offer id, listing id) of each finished deal.
  List<List<String>> deals() => [
        for (final sold in _sold())
          [seedId('offer-${sold['id']}'), sold['id'] as String],
      ];

  /// Reviews.
  List<Row> reviews() => [for (final r in mockReviews()) _row(r.toMap())];

  /// Posts.
  List<Row> posts() => [for (final post in mockPosts()) _row(post.toMap())];

  /// Post photos.
  List<Row> postImages() => [
        for (final post in mockPosts())
          for (final image in post.images)
            {
              'id': _id(image.id),
              'post_id': _id(post.id),
              'path': _photo(image.path, 'post-images', post.authorId,
                  '${_id(post.id)}/sample'),
              'position': image.position,
            },
      ];

  /// Comments, then their replies.
  List<Row> comments({required bool replies}) => [
        for (final comment in mockComments())
          if ((comment.parentId != null) == replies) _row(comment.toMap()),
      ];

  /// Likes, a few hours after each post.
  List<Row> likes() {
    final likes = mockLikes();
    return [
      for (final post in mockPosts())
        for (var i = 0; i < (likes[post.id] ?? []).length; i++)
          {
            'post_id': _id(post.id),
            'user_id': _id(likes[post.id]![i]),
            'created_at': _utc(post.createdAt.add(Duration(hours: i + 1))),
          },
    ];
  }

  /// Follows.
  List<Row> follows() => [for (final f in mockFollows()) _row(f.toMap())];

  /// Events. Dates count from the day the seed first runs.
  List<Row> events() => [
        for (final event in mockEvents(now))
          _row(event.toMap())
            ..['image_path'] = _photo(event.imagePath!, 'post-images',
                event.organizerId, 'events/${_id(event.id)}'),
      ];

  /// Who is going to each event.
  List<Row> rsvps() {
    final rsvps = mockRsvps();
    return [
      for (final event in mockEvents(now))
        for (var i = 0; i < (rsvps[event.id] ?? []).length; i++)
          {
            'event_id': _id(event.id),
            'user_id': _id(rsvps[event.id]![i]),
            'created_at': _utc(event.createdAt.add(Duration(hours: i + 1))),
          },
    ];
  }

  /// The sample chats as [conversations, members, messages].
  Future<List<List<Row>>> chats() async {
    final chats = <Row>[], members = <Row>[], messages = <Row>[];
    final repository = MockChatRepository(currentUser: () => mockFarida);
    for (final chat in await repository.getConversations()) {
      final id = _id(chat.id);
      final listing = chat.listingId;
      final sent = await repository.getMessages(chat.id);
      chats.add({
        'id': id,
        'listing_id': listing == null ? null : _id(listing),
        'created_at': _utc(sent.first.createdAt),
      });
      for (final user in [mockFarida, chat.otherUserId]) {
        members.add({'conversation_id': id, 'user_id': _id(user)});
      }
      for (final message in sent) {
        messages.add({
          'id': _id(message.id),
          'conversation_id': id,
          'sender_id': _id(message.senderId),
          'body': message.body,
          'created_at': _utc(message.createdAt),
        });
      }
    }
    return [chats, members, messages];
  }
}
