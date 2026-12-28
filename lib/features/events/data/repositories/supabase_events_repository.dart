// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/constants/storage_buckets.dart';
import '../../../community/data/repositories/supabase_community_helpers.dart';
import '../models/event.dart';
import '../models/event_exception.dart';
import 'events_repository.dart';

/// Events and RSVPs stored in Supabase. Row level security lets only the
/// organizer change an event; the check_event_capacity trigger refuses an
/// RSVP to a full event; a trigger creates the "rsvp" notification.
class SupabaseEventsRepository implements EventsRepository {
  /// Uses the client from supabaseProvider.
  SupabaseEventsRepository(this._client);
  final SupabaseClient _client;

  /// An event with its number of RSVPs.
  static const columns = '*, event_rsvps(count)';

  /// Builds an Event from a row selected with [columns].
  /// [goingIds] are the events the signed-in user RSVP'd to.
  static Event eventFromRow(Map<String, dynamic> row, Set<String> goingIds) {
    return Event.fromMap({
      ...row,
      'going_count': embeddedCount(row['event_rsvps']),
      'is_going': goingIds.contains(row['id']),
    });
  }

  /// Turns a database error into an EventException the screens understand.
  static Object eventError(Object error) {
    if (error is EventException || error is! PostgrestException) return error;
    if (error.code == 'P0001' && error.message.contains('full')) {
      return EventException(EventError.full);
    }
    switch (error.code) {
      case '42501':
        return EventException(EventError.notOwner);
      case '23514': // a check: text length, capacity, price or end time
      case '22P02': // a value of the wrong type
        return EventException(EventError.invalid);
      case '23503':
        return EventException(EventError.notFound);
    }
    return error;
  }

  // The signed-in user's id, or EventError.notSignedIn.
  String _me() {
    final user = _client.auth.currentUser;
    if (user == null) throw EventException(EventError.notSignedIn);
    return user.id;
  }

  // Turns rows into events, with "I'm going" from one extra query.
  Future<List<Event>> _toEvents(List<Map<String, dynamic>> rows) async {
    final user = _client.auth.currentUser;
    var going = <String>{};
    if (user != null && rows.isNotEmpty) {
      final rsvps = await _client
          .from('event_rsvps')
          .select('event_id')
          .eq('user_id', user.id)
          .inFilter('event_id', [for (final row in rows) row['id']]);
      going = {for (final rsvp in rsvps) rsvp['event_id'] as String};
    }
    return [for (final row in rows) eventFromRow(row, going)];
  }

  @override
  Future<List<Event>> getUpcoming({
    List<String>? hobbyIds,
    int? governorateId,
    EventType? type,
    int limit = 50,
  }) async {
    try {
      var query = _client
          .from('events')
          .select(columns)
          .gte('starts_at', DateTime.now().toUtc().toIso8601String());
      if (hobbyIds != null && hobbyIds.isNotEmpty) {
        query = query.inFilter('hobby_id', hobbyIds);
      }
      if (governorateId != null) {
        query = query.eq('governorate_id', governorateId);
      }
      if (type != null) query = query.eq('type', type.name);
      final rows = await query.order('starts_at', ascending: true).limit(limit);
      return await _toEvents(rows);
    } catch (e) {
      throw eventError(e);
    }
  }

  @override
  Future<Event?> getEventById(String eventId) async {
    try {
      final row = await _client
          .from('events')
          .select(columns)
          .eq('id', eventId)
          .maybeSingle();
      if (row == null) return null;
      return (await _toEvents([row])).single;
    } catch (e) {
      throw eventError(e);
    }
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
    final me = _me();
    String? uploaded;
    try {
      if (imagePath != null) {
        uploaded = await uploadPostImage(_client, me, 'events', imagePath);
      }
      final row = await _client
          .from('events')
          .insert({
            'organizer_id': me,
            'hobby_id': hobbyId,
            'type': type.name,
            'title': title.trim(),
            'description': description.trim(),
            'image_path': uploaded,
            'governorate_id': governorateId,
            'venue': venue.trim(),
            'lat': lat,
            'lng': lng,
            'starts_at': startsAt.toUtc().toIso8601String(),
            'ends_at': endsAt?.toUtc().toIso8601String(),
            'capacity': capacity,
            'price': price,
          })
          .select(columns)
          .single();
      return eventFromRow(row, {});
    } catch (e) {
      if (uploaded != null) await removePostImages(_client, [uploaded]);
      throw eventError(e);
    }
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
    final me = _me();
    final old = await getEventById(eventId);
    if (old == null) throw EventException(EventError.notFound);
    String? uploaded;
    final List<Map<String, dynamic>> rows;
    try {
      if (newImagePath != null) {
        uploaded = await uploadPostImage(_client, me, 'events', newImagePath);
      }
      rows = await _client
          .from('events')
          .update({
            'hobby_id': hobbyId,
            'type': type.name,
            'title': title.trim(),
            'description': description.trim(),
            'governorate_id': governorateId,
            'venue': venue.trim(),
            'lat': lat,
            'lng': lng,
            'starts_at': startsAt.toUtc().toIso8601String(),
            'ends_at': endsAt?.toUtc().toIso8601String(),
            'capacity': capacity,
            'price': price,
            if (removeImage || uploaded != null) 'image_path': uploaded,
          })
          .eq('id', eventId)
          .select(columns);
    } catch (e) {
      if (uploaded != null) await removePostImages(_client, [uploaded]);
      throw eventError(e);
    }
    // Row level security changes nothing on someone else's event.
    if (rows.isEmpty) {
      if (uploaded != null) await removePostImages(_client, [uploaded]);
      throw EventException(EventError.notOwner);
    }
    if ((removeImage || uploaded != null) && old.imagePath != null) {
      await removePostImages(_client, [old.imagePath!]);
    }
    return (await _toEvents(rows)).single;
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    _me();
    final event = await getEventById(eventId);
    if (event == null) throw EventException(EventError.notFound);
    final List<Map<String, dynamic>> deleted;
    try {
      deleted =
          await _client.from('events').delete().eq('id', eventId).select('id');
    } catch (e) {
      throw eventError(e);
    }
    // Row level security deletes nothing for someone else's event.
    if (deleted.isEmpty) throw EventException(EventError.notOwner);
    if (event.imagePath != null) {
      await removePostImages(_client, [event.imagePath!]);
    }
  }

  @override
  Future<void> rsvp(String eventId) async {
    final me = _me();
    try {
      await _client
          .from('event_rsvps')
          .insert({'event_id': eventId, 'user_id': me});
    } catch (e) {
      if (isDuplicate(e)) return; // RSVP twice does nothing
      throw eventError(e);
    }
  }

  @override
  Future<void> cancelRsvp(String eventId) async {
    final me = _me();
    try {
      await _client
          .from('event_rsvps')
          .delete()
          .match({'event_id': eventId, 'user_id': me});
    } catch (e) {
      throw eventError(e);
    }
  }

  @override
  Future<List<String>> getAttendeeIds(String eventId) async {
    try {
      final rows = await _client
          .from('event_rsvps')
          .select('user_id')
          .eq('event_id', eventId)
          .order('created_at', ascending: true);
      return [for (final row in rows) row['user_id'] as String];
    } catch (e) {
      throw eventError(e);
    }
  }

  @override
  String getImageUrl(String path) {
    return _client.storage.from(StorageBuckets.postImages).getPublicUrl(path);
  }
}
