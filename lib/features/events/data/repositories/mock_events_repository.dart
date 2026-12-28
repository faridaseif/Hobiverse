// Owner: M2.
import '../../../../core/constants/enums.dart';
import '../models/event.dart';
import '../models/event_exception.dart';
import 'events_repository.dart';
import 'mock_events_data.dart';

/// Keeps events and RSVPs in memory and follows the same rules as the
/// database (organizer-only delete, capacity, field limits).
class MockEventsRepository implements EventsRepository {
  /// [currentUser] says who is signed in ('' means nobody).
  MockEventsRepository(this._currentUser);

  final String Function() _currentUser;
  final List<Event> _events = mockEvents(DateTime.now());
  final Map<String, List<String>> _rsvps = mockRsvps();
  int _nextId = 100;

  // Adds the RSVP count and the "I'm going" mark.
  Event _withCounts(Event event) {
    final going = _rsvps[event.id] ?? [];
    return event.copyWith(
      goingCount: going.length,
      isGoing: going.contains(_currentUser()),
    );
  }

  @override
  Future<List<Event>> getUpcoming({
    List<String>? hobbyIds,
    int? governorateId,
    EventType? type,
    int limit = 50,
  }) async {
    final now = DateTime.now();
    final result = _events.where((e) {
      if (e.startsAt.isBefore(now)) return false;
      if (hobbyIds != null && hobbyIds.isNotEmpty) {
        if (!hobbyIds.contains(e.hobbyId)) return false;
      }
      if (governorateId != null && e.governorateId != governorateId) {
        return false;
      }
      return type == null || e.type == type;
    }).toList();
    result.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return [for (final e in result.take(limit)) _withCounts(e)];
  }

  @override
  Future<Event?> getEventById(String eventId) async {
    final index = _events.indexWhere((e) => e.id == eventId);
    return index == -1 ? null : _withCounts(_events[index]);
  }

  @override
  Future<Event> createEvent({
    required String hobbyId,
    required EventType type,
    required String title,
    String description = '',
    required int governorateId,
    required String venue,
    double? lat,
    double? lng,
    required DateTime startsAt,
    DateTime? endsAt,
    int? capacity,
    double price = 0,
    String? imagePath,
  }) async {
    final me = _signedInUser();
    final cleanTitle = title.trim();
    final cleanVenue = venue.trim();
    _check(
        cleanTitle, cleanVenue, description, startsAt, endsAt, capacity, price);

    _nextId++;
    final event = Event(
      id: 'event-$_nextId',
      organizerId: me,
      hobbyId: hobbyId,
      type: type,
      title: cleanTitle,
      description: description.trim(),
      imagePath: imagePath,
      governorateId: governorateId,
      venue: cleanVenue,
      lat: lat,
      lng: lng,
      startsAt: startsAt,
      endsAt: endsAt,
      capacity: capacity,
      price: price,
      createdAt: DateTime.now(),
    );
    _events.add(event);
    return _withCounts(event);
  }

  // The same checks as the events table.
  void _check(String title, String venue, String description, DateTime startsAt,
      DateTime? endsAt, int? capacity, double price) {
    final badText = title.isEmpty ||
        title.length > Event.maxTitle ||
        venue.isEmpty ||
        venue.length > Event.maxVenue ||
        description.trim().length > Event.maxDescription;
    final badNumbers = (capacity != null && capacity <= 0) ||
        price < 0 ||
        (endsAt != null && !endsAt.isAfter(startsAt));
    if (badText || badNumbers) throw EventException(EventError.invalid);
  }

  @override
  Future<Event> updateEvent(
    String eventId, {
    required String hobbyId,
    required EventType type,
    required String title,
    String description = '',
    required int governorateId,
    required String venue,
    double? lat,
    double? lng,
    required DateTime startsAt,
    DateTime? endsAt,
    int? capacity,
    double price = 0,
    String? newImagePath,
    bool removeImage = false,
  }) async {
    final me = _signedInUser();
    final index = _index(eventId);
    final old = _events[index];
    if (old.organizerId != me) throw EventException(EventError.notOwner);
    _check(title.trim(), venue.trim(), description, startsAt, endsAt, capacity,
        price);
    _events[index] = Event(
      id: old.id,
      organizerId: old.organizerId,
      hobbyId: hobbyId,
      type: type,
      title: title.trim(),
      description: description.trim(),
      imagePath: removeImage ? null : newImagePath ?? old.imagePath,
      governorateId: governorateId,
      venue: venue.trim(),
      lat: lat,
      lng: lng,
      startsAt: startsAt,
      endsAt: endsAt,
      capacity: capacity,
      price: price,
      createdAt: old.createdAt,
    );
    return _withCounts(_events[index]);
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    final me = _signedInUser();
    final index = _index(eventId);
    if (_events[index].organizerId != me) {
      throw EventException(EventError.notOwner);
    }
    _events.removeAt(index);
    _rsvps.remove(eventId);
  }

  @override
  Future<void> rsvp(String eventId) async {
    final me = _signedInUser();
    final event = _events[_index(eventId)];
    final going = _rsvps.putIfAbsent(eventId, () => []);
    if (going.contains(me)) return;
    // Like the database trigger check_event_capacity.
    if (event.capacity != null && going.length >= event.capacity!) {
      throw EventException(EventError.full);
    }
    going.add(me);
  }

  @override
  Future<void> cancelRsvp(String eventId) async {
    _rsvps[eventId]?.remove(_signedInUser());
  }

  @override
  Future<List<String>> getAttendeeIds(String eventId) async {
    return List.of(_rsvps[eventId] ?? []);
  }

  // The mock keeps asset or local file paths, so there is nothing to convert.
  @override
  String getImageUrl(String path) => path;

  // The signed-in user's id, or an error when nobody is signed in.
  String _signedInUser() {
    final me = _currentUser();
    if (me.isEmpty) throw EventException(EventError.notSignedIn);
    return me;
  }

  // The index of an event, or an error if it does not exist.
  int _index(String eventId) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index == -1) throw EventException(EventError.notFound);
    return index;
  }
}
