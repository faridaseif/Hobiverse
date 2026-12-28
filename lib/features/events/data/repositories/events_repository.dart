// CONTRACT for events. Owner: M2.
// Other members use ONLY this interface, never the tables directly.
import '../../../../core/constants/enums.dart';
import '../models/event.dart';

/// Workshops and meetups, and who is going.
abstract class EventsRepository {
  /// Events that have not started yet, soonest first. Every filter is optional.
  /// M3's feed uses this with [hobbyIds] and [governorateId].
  Future<List<Event>> getUpcoming({
    List<String>? hobbyIds,
    int? governorateId,
    EventType? type,
    int limit = 50,
  });

  /// One event, or null if it was deleted.
  Future<Event?> getEventById(String eventId);

  /// Creates an event organized by the signed-in user.
  /// [imagePath] is a local file to upload, or null. [lat] and [lng] are the
  /// pin on the map, or null.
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
  });

  /// Changes the signed-in user's own event. The photo stays unless
  /// [newImagePath] (a local file) replaces it or [removeImage] is true.
  /// Without [lat] and [lng] the pin is removed.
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
  });

  /// Deletes the signed-in user's own event (and its RSVPs).
  Future<void> deleteEvent(String eventId);

  /// The signed-in user is going. Twice does nothing.
  /// Throws EventError.full when every place is taken.
  Future<void> rsvp(String eventId);

  /// Cancels the signed-in user's RSVP.
  Future<void> cancelRsvp(String eventId);

  /// Who is going, in the order they RSVP'd.
  Future<List<String>> getAttendeeIds(String eventId);

  /// The web address of an event photo, from its path.
  String getImageUrl(String path);
}
