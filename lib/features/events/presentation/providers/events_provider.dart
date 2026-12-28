// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../../community/presentation/providers/community_changes_provider.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../data/models/event.dart';
import 'events_repository_provider.dart';

/// Upcoming events with the chosen hobby, governorate and type.
final eventsProvider =
    AsyncNotifierProvider<EventsNotifier, List<Event>>(EventsNotifier.new);

/// Loads upcoming events, changes the filters and creates events.
class EventsNotifier extends AsyncNotifier<List<Event>> {
  String? hobbyId; // null means every hobby
  int? governorateId; // null means all of Egypt
  EventType? type; // null means workshops and meetups

  /// True when a hobby or governorate filter is on.
  bool get hasFilters => hobbyId != null || governorateId != null;

  /// Loads the list again when the signed-in user changes ("going" marks).
  @override
  Future<List<Event>> build() {
    ref.watch(communityCurrentUserProvider);
    return ref.watch(eventsRepositoryProvider).getUpcoming(
          hobbyIds: hobbyId == null ? null : [hobbyId!],
          governorateId: governorateId,
          type: type,
          limit: 200,
        );
  }

  /// Sets every filter at once (null clears one) and reloads.
  Future<void> setFilters({
    String? hobbyId,
    int? governorateId,
    EventType? type,
  }) async {
    this.hobbyId = hobbyId;
    this.governorateId = governorateId;
    this.type = type;
    ref.invalidateSelf();
    await future;
  }

  /// Publishes an event organized by the signed-in user.
  /// Errors are rethrown so the form can show a SnackBar.
  Future<Event> createEvent({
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
    String? imagePath,
  }) async {
    final event = await ref.read(eventsRepositoryProvider).createEvent(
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
          imagePath: imagePath,
        );
    ref.read(communityChangesProvider.notifier).changed();
    ref.invalidateSelf();
    await future;
    return event;
  }
}
