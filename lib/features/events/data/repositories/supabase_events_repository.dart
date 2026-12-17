// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../models/event.dart';
import 'events_repository.dart';

/// The real implementation backed by Supabase (events, event_rsvps; the
/// capacity trigger raises "This event is full"). Phase 7.
class SupabaseEventsRepository implements EventsRepository {
  /// Uses the client from supabaseProvider.
  SupabaseEventsRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<Event>> getUpcoming({
    List<String>? hobbyIds,
    int? governorateId,
    EventType? type,
    int limit = 50,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Event?> getEventById(String eventId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<Event> createEvent({
    required String hobbyId,
    required EventType type,
    required String title,
    String description = '',
    required int governorateId,
    required String venue,
    required DateTime startsAt,
    DateTime? endsAt,
    int? capacity,
    double price = 0,
    String? imagePath,
  }) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> deleteEvent(String eventId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<void> rsvp(String eventId) => throw UnimplementedError('Phase 7');

  @override
  Future<void> cancelRsvp(String eventId) =>
      throw UnimplementedError('Phase 7');

  @override
  Future<List<String>> getAttendeeIds(String eventId) =>
      throw UnimplementedError('Phase 7');

  @override
  String getImageUrl(String path) => throw UnimplementedError('Phase 7');
}
