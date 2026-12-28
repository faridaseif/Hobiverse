// Owner: M2.
import '../../../../core/constants/enums.dart';
import '../../../location/data/models/geo_point.dart';

/// A workshop or meetup (a row of the events table), with its RSVP counts.
/// Local hobby groups are meetups; there is no separate groups table.
class Event {
  /// The same limits as the events table.
  static const maxTitle = 120;
  static const maxDescription = 4000;
  static const maxVenue = 300;

  /// Creates an event.
  Event({
    required this.id,
    required this.organizerId,
    required this.hobbyId,
    required this.type,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.governorateId,
    required this.venue,
    required this.lat,
    required this.lng,
    required this.startsAt,
    required this.endsAt,
    required this.capacity,
    required this.price,
    required this.createdAt,
    this.goingCount = 0,
    this.isGoing = false,
  });

  final String id;
  final String organizerId;
  final String hobbyId;
  final EventType type;
  final String title; // 1 to 120 characters
  final String description; // up to 4000 characters, may be empty
  final String? imagePath; // object path in the post-images bucket
  final int governorateId;
  final String venue; // the exact address, meant to be found
  final double? lat; // the pin on the map, null without one
  final double? lng;
  final DateTime startsAt;
  final DateTime? endsAt; // after startsAt when given
  final int? capacity; // null means no limit
  final double price; // EGP, 0 means free
  final DateTime createdAt;
  final int goingCount; // counted from event_rsvps
  final bool isGoing; // the signed-in user RSVP'd

  /// The pin on the map, or null when the organizer didn't set one.
  GeoPoint? get point =>
      lat == null || lng == null ? null : GeoPoint(lat: lat!, lng: lng!);

  /// True when every place is taken.
  bool get isFull => capacity != null && goingCount >= capacity!;

  /// Places left, or null when there is no limit.
  int? get spotsLeft => capacity == null ? null : capacity! - goingCount;

  /// Builds an event from a database row, with counts if they were added.
  factory Event.fromMap(Map<String, dynamic> map) {
    final endsAt = map['ends_at'] as String?;
    return Event(
      id: map['id'] as String,
      organizerId: map['organizer_id'] as String,
      hobbyId: map['hobby_id'] as String,
      type: EventType.values.byName(map['type'] as String),
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      imagePath: map['image_path'] as String?,
      governorateId: map['governorate_id'] as int,
      venue: map['venue'] as String,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      // Supabase sends UTC times; the screens show local time.
      startsAt: DateTime.parse(map['starts_at'] as String).toLocal(),
      endsAt: endsAt == null ? null : DateTime.parse(endsAt).toLocal(),
      capacity: map['capacity'] as int?,
      price: (map['price'] as num? ?? 0).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      goingCount: map['going_count'] as int? ?? 0,
      isGoing: map['is_going'] as bool? ?? false,
    );
  }

  /// Turns the event into a row of the events table (counts not included).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'organizer_id': organizerId,
      'hobby_id': hobbyId,
      'type': type.name,
      'title': title,
      'description': description,
      'image_path': imagePath,
      'governorate_id': governorateId,
      'venue': venue,
      'lat': lat,
      'lng': lng,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt?.toIso8601String(),
      'capacity': capacity,
      'price': price,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Returns a copy with new RSVP counts.
  Event copyWith({int? goingCount, bool? isGoing}) {
    return Event(
      id: id,
      organizerId: organizerId,
      hobbyId: hobbyId,
      type: type,
      title: title,
      description: description,
      imagePath: imagePath,
      governorateId: governorateId,
      venue: venue,
      lat: lat,
      lng: lng,
      startsAt: startsAt,
      endsAt: endsAt,
      capacity: capacity,
      price: price,
      createdAt: createdAt,
      goingCount: goingCount ?? this.goingCount,
      isGoing: isGoing ?? this.isGoing,
    );
  }
}
