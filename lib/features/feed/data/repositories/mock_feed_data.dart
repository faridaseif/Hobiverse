// Owner: M3. Sample events and posts from around Egypt.
import '../../../../core/constants/enums.dart';
import '../models/feed_item.dart';

// Governorate ids follow the order in supabase/seed.sql.
const _cairo = 1;
const _giza = 2;
const _alexandria = 3;

// A short way to write one event, [days] after [now].
FeedItem _event(
  DateTime now,
  int number,
  String hobby,
  EventType type,
  int days,
  int governorate,
  String host,
  String title,
  String body,
  int? spotsLeft,
) {
  final day = DateTime(now.year, now.month, now.day + days, 18);
  return FeedItem(
    id: 'event-$number',
    kind: FeedItemKind.event,
    hobbyId: 'hobby-$hobby',
    authorName: host,
    title: title,
    body: body,
    createdAt: now.subtract(const Duration(days: 3)),
    imagePath: 'assets/images/hobbies/$hobby.jpg',
    governorateId: governorate,
    startsAt: day,
    eventType: type,
    spotsLeft: spotsLeft,
  );
}

/// Workshops and meetups in the next few weeks.
List<FeedItem> mockFeedEvents(DateTime now) {
  return [
    _event(now, 1, 'photography', EventType.meetup, 3, _cairo, 'Nour',
        'Photo walk on Al-Muizz Street', 'Golden hour walk, all levels.', 8),
    _event(now, 2, 'art', EventType.workshop, 5, _cairo, 'Salma',
        'Watercolour basics in Zamalek', 'Paper and paints included.', 4),
    _event(now, 3, 'music', EventType.meetup, 6, _alexandria, 'Omar',
        'Acoustic jam at Stanley', 'Bring your guitar or just sing.', null),
    _event(now, 4, 'crochet', EventType.workshop, 9, _giza, 'Mariam',
        'Crochet your first granny square', 'Hooks and yarn provided.', 0),
    _event(now, 5, 'gaming', EventType.meetup, 10, _cairo, 'Youssef',
        'FIFA tournament in Maadi', 'Teams of two, sign up early.', 12),
    _event(
        now,
        6,
        'plants',
        EventType.meetup,
        12,
        _giza,
        'Nour',
        'Plant cutting swap in Sheikh Zayed',
        'Bring a cutting, take one.',
        null),
  ];
}

// A short way to write one post, [hours] before [now].
FeedItem _post(
  DateTime now,
  int number,
  String hobby,
  int hours,
  String author,
  String title,
  String body,
  int likes,
  int comments, {
  String? photo,
}) {
  return FeedItem(
    id: 'post-$number',
    kind: FeedItemKind.post,
    hobbyId: 'hobby-$hobby',
    authorName: author,
    title: title,
    body: body,
    createdAt: now.subtract(Duration(hours: hours)),
    imagePath: photo == null ? null : 'assets/images/listings/$photo.jpg',
    likeCount: likes,
    commentCount: comments,
  );
}

/// Recent posts and questions from the hobby communities.
List<FeedItem> mockFeedPosts(DateTime now) {
  return [
    _post(now, 1, 'photography', 2, 'Nour', 'Best lens for street photos?',
        'I have a Canon 700D with the kit lens. Is a 50mm worth it?', 14, 6,
        photo: 'canon'),
    _post(now, 2, 'crochet', 5, 'Mariam', 'My first blanket is done!',
        'Took me three months of evenings. Cotton yarn from Attaba.', 41, 12,
        photo: 'cotton_yarn'),
    _post(now, 3, 'music', 8, 'Omar', 'Where to fix a guitar in Alex?',
        'The action on my Yamaha is too high. Any shop you trust?', 6, 4),
    _post(now, 4, 'art', 20, 'Salma', 'Daily sketch challenge, day 30',
        'One small watercolour every day for a month. Join me!', 33, 9,
        photo: 'colorset'),
    _post(now, 5, 'lego', 30, 'Omar', 'Technic or Creator first?',
        'My nephew is 9. Which one should he start with?', 9, 7),
    _post(
        now,
        6,
        'baking',
        44,
        'Farida',
        'No-knead bread that never fails',
        'Flour, water, salt and a little yeast. Recipe in the comments.',
        52,
        18,
        photo: 'mixer'),
  ];
}
