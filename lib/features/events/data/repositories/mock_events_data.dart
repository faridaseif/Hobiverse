// Owner: M2. Sample events for the mock repository.
import '../../../../core/constants/enums.dart';
// DEV ONLY: the fake users are shared with M1's mock data.
import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import '../models/event.dart';

// Governorate ids follow the order in supabase/seed.sql.
const _cairo = 1;
const _giza = 2;
const _alexandria = 3;

// Builds one event [days] from [now] at [hour] o'clock, lasting [hours].
Event _event(
  DateTime now,
  int number,
  String organizer,
  String hobby,
  EventType type,
  String title,
  String description,
  int governorate,
  String venue, {
  required int days,
  int hour = 18,
  int hours = 2,
  int? capacity,
  double price = 0,
  double? lat,
  double? lng,
}) {
  final day = DateTime(now.year, now.month, now.day + days, hour);
  return Event(
    id: 'event-$number',
    organizerId: organizer,
    hobbyId: 'hobby-$hobby',
    type: type,
    title: title,
    description: description,
    imagePath: 'assets/images/hobbies/$hobby.jpg',
    governorateId: governorate,
    venue: venue,
    lat: lat,
    lng: lng,
    startsAt: day,
    endsAt: day.add(Duration(hours: hours)),
    capacity: capacity,
    price: price,
    createdAt: now.subtract(Duration(days: number)),
  );
}

/// The sample events. Dates are relative to [now], so they stay upcoming.
/// event-8 is in the past and never shows in the upcoming list.
List<Event> mockEvents(DateTime now) {
  return [
    _event(
        now,
        1,
        mockSalma,
        'crochet',
        EventType.workshop,
        'Amigurumi for beginners',
        'Make your first crochet bunny. Yarn and hooks included.',
        _cairo,
        'Cairo Craft Hub, 26th of July St, Zamalek',
        lat: 30.0609,
        lng: 31.2197,
        days: 3,
        capacity: 12,
        price: 350),
    _event(
        now,
        2,
        mockOmar,
        'photography',
        EventType.meetup,
        'Golden hour photo walk on Al-Muizz Street',
        'Bring any camera or phone. We meet at Bab Al-Futuh.',
        _cairo,
        'Bab Al-Futuh, Al-Muizz Street, Old Cairo',
        lat: 30.0553,
        lng: 31.2633,
        days: 5,
        hour: 16),
    _event(
        now,
        3,
        mockNour,
        'plants',
        EventType.meetup,
        'Plant swap at Al-Azhar Park',
        'Bring cuttings or pots to swap. A monthly local group.',
        _cairo,
        'Al-Azhar Park main gate, Salah Salem Rd',
        lat: 30.0405,
        lng: 31.2647,
        days: 7,
        hour: 10,
        hours: 3),
    _event(
        now,
        4,
        mockMariam,
        'baking',
        EventType.workshop,
        'Sourdough basics',
        'Feed a starter and bake your first loaf.',
        _alexandria,
        'Mariam\'s Kitchen Studio, Smouha',
        lat: 31.2156,
        lng: 29.9553,
        days: 4,
        capacity: 2,
        price: 450),
    _event(
        now,
        5,
        mockYoussef,
        'gaming',
        EventType.meetup,
        'FIFA night',
        'Weekly local group. Controllers provided.',
        _cairo,
        'Level Up Lounge, Abbas El Akkad St, Nasr City',
        lat: 30.0561,
        lng: 31.3367,
        days: 2,
        hour: 20,
        hours: 3,
        capacity: 16),
    _event(
        now,
        6,
        mockFarida,
        'art',
        EventType.workshop,
        'Sketching the Pyramids',
        'Pencil sketching with a view. Paper and pencils included.',
        _giza,
        'Giza Plateau visitor entrance, Al Haram',
        lat: 29.987,
        lng: 31.13,
        days: 10,
        hour: 8,
        hours: 3,
        capacity: 10,
        price: 200),
    _event(
        now,
        7,
        mockOmar,
        'sports',
        EventType.meetup,
        'Padel mixer',
        'Mixed levels; we rotate partners every game.',
        _cairo,
        'Padel Point, 90th Street, New Cairo',
        lat: 30.0263,
        lng: 31.4913,
        days: 6,
        hour: 19,
        capacity: 8,
        price: 300),
    _event(now, 8, mockSalma, 'lego', EventType.meetup, 'LEGO build-off',
        'This one already happened.', _alexandria, 'Bibliotheca Alexandrina',
        days: -10),
    // From M3's feed samples.
    _event(
        now,
        9,
        mockSalma,
        'art',
        EventType.workshop,
        'Watercolour basics in Zamalek',
        'Paper and paints included.',
        _cairo,
        'Cairo Craft Hub, 26th of July St, Zamalek',
        lat: 30.0609,
        lng: 31.2197,
        days: 12,
        capacity: 8,
        price: 250),
    _event(
        now,
        10,
        mockOmar,
        'music',
        EventType.meetup,
        'Acoustic jam at Stanley',
        'Bring your guitar or just sing.',
        _alexandria,
        'Stanley Bridge, Alexandria',
        days: 14),
  ];
}

/// Who is going to each event (event id to user ids), in RSVP order.
Map<String, List<String>> mockRsvps() {
  return {
    'event-1': [mockFarida, mockNour, mockMariam],
    'event-2': [mockFarida, mockSalma],
    'event-4': [mockSalma, mockNour], // full: capacity 2
    'event-5': [mockOmar],
    'event-6': [mockSalma],
  };
}
