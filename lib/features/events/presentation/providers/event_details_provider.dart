// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../community/presentation/providers/community_changes_provider.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../../core/constants/enums.dart';
import '../../data/models/event.dart';
import 'events_provider.dart';
import 'events_repository_provider.dart';

/// One event with its RSVP count (null once it is deleted).
final eventDetailsProvider = AsyncNotifierProvider.autoDispose
    .family<EventDetailsNotifier, Event?, String>(
  EventDetailsNotifier.new,
  retry: (count, error) => null,
);

/// Loads one event, RSVPs or cancels, and deletes it.
/// Every method rethrows errors so the screen can show a SnackBar.
class EventDetailsNotifier extends AsyncNotifier<Event?> {
  /// Remembers which event to load.
  EventDetailsNotifier(this.eventId);

  final String eventId;

  /// Loads the event (the "going" mark depends on the signed-in user).
  @override
  Future<Event?> build() {
    ref.watch(communityCurrentUserProvider);
    return ref.watch(eventsRepositoryProvider).getEventById(eventId);
  }

  /// RSVPs, or cancels the RSVP if you are already going.
  /// A full event fails with EventError.full.
  Future<void> toggleRsvp() async {
    final event = state.value;
    if (event == null) return;
    final repository = ref.read(eventsRepositoryProvider);
    if (event.isGoing) {
      await repository.cancelRsvp(eventId);
    } else {
      await repository.rsvp(eventId);
    }
    await _reloadAll();
  }

  /// Saves changes to your own event. The photo stays unless there is a
  /// [newImagePath] or [removeImage] is true.
  Future<void> updateEvent({
    required String hobbyId,
    required EventType type,
    required String title,
    required String description,
    required int governorateId,
    required String venue,
    double? lat,
    double? lng,
    required DateTime startsAt,
    DateTime? endsAt,
    int? capacity,
    required double price,
    String? newImagePath,
    bool removeImage = false,
  }) async {
    await ref.read(eventsRepositoryProvider).updateEvent(
          eventId,
          hobbyId: hobbyId,
          type: type,
          title: title,
          description: description,
          governorateId: governorateId,
          venue: venue,
          lat: lat,
          lng: lng,
          startsAt: startsAt,
          endsAt: endsAt,
          capacity: capacity,
          price: price,
          newImagePath: newImagePath,
          removeImage: removeImage,
        );
    await _reloadAll();
  }

  /// Deletes your own event, with its RSVPs.
  Future<void> deleteEvent() async {
    await ref.read(eventsRepositoryProvider).deleteEvent(eventId);
    await _reloadAll();
  }

  // The list, the attendees and this event show the change.
  Future<void> _reloadAll() async {
    ref.read(communityChangesProvider.notifier).changed();
    ref.invalidate(eventsProvider);
    ref.invalidate(eventAttendeesProvider(eventId));
    ref.invalidateSelf();
    await future;
  }
}

/// Who is going to one event.
final eventAttendeesProvider = AsyncNotifierProvider.autoDispose
    .family<EventAttendeesNotifier, List<String>, String>(
  EventAttendeesNotifier.new,
  retry: (count, error) => null,
);

/// Loads the attendees of one event.
class EventAttendeesNotifier extends AsyncNotifier<List<String>> {
  /// Remembers which event to load.
  EventAttendeesNotifier(this.eventId);

  final String eventId;

  /// Loads the user ids, in RSVP order.
  @override
  Future<List<String>> build() {
    return ref.watch(eventsRepositoryProvider).getAttendeeIds(eventId);
  }
}
