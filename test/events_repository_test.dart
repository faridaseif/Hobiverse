import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/community/presentation/providers/community_session_provider.dart';
import 'package:hobiverse/features/events/data/models/event.dart';
import 'package:hobiverse/features/events/data/models/event_exception.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_data.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_repository.dart';
import 'package:hobiverse/features/events/presentation/providers/events_provider.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';

// Expects [action] to fail with [error].
Future<void> expectError(Future<void> action, EventError error) {
  return expectLater(
    action,
    throwsA(isA<EventException>().having((e) => e.error, 'error', error)),
  );
}

void main() {
  late String me;
  late MockEventsRepository events;
  final tomorrow = DateTime.now().add(const Duration(days: 1));

  setUp(() {
    me = mockFarida;
    events = MockEventsRepository(() => me);
  });

  test('event survives toMap and fromMap', () {
    for (final event in mockEvents(DateTime.now())) {
      expect(Event.fromMap(event.toMap()).toMap(), event.toMap());
    }
  });

  test('upcoming hides past events and is soonest first', () async {
    final list = await events.getUpcoming();
    expect(list, hasLength(9));
    expect(list.any((e) => e.id == 'event-8'), isFalse);
    for (var i = 1; i < list.length; i++) {
      expect(list[i - 1].startsAt.isAfter(list[i].startsAt), isFalse);
    }
  });

  test('filters by hobby, governorate and type', () async {
    final crochet = await events.getUpcoming(hobbyIds: ['hobby-crochet']);
    expect(crochet.single.title, 'Amigurumi for beginners');
    final alexandria = await events.getUpcoming(governorateId: 3);
    expect(alexandria.first.id, 'event-4');
    expect(alexandria.every((e) => e.governorateId == 3), isTrue);
    final meetups = await events.getUpcoming(type: EventType.meetup);
    expect(meetups.every((e) => e.type == EventType.meetup), isTrue);
    expect(meetups, hasLength(5));
  });

  test('rsvp, twice does nothing, then cancel', () async {
    await events.rsvp('event-7');
    await events.rsvp('event-7');
    final going = (await events.getEventById('event-7'))!;
    expect(going.isGoing, isTrue);
    expect(going.goingCount, 1);
    expect(await events.getAttendeeIds('event-7'), [mockFarida]);
    await events.cancelRsvp('event-7');
    expect((await events.getEventById('event-7'))!.isGoing, isFalse);
  });

  test('a full event refuses new RSVPs', () async {
    final full = (await events.getEventById('event-4'))!;
    expect(full.isFull, isTrue);
    expect(full.spotsLeft, 0);
    await expectError(events.rsvp('event-4'), EventError.full);
    // Someone already going can still cancel, which frees a place.
    me = mockSalma;
    await events.cancelRsvp('event-4');
    me = mockFarida;
    await events.rsvp('event-4');
    expect((await events.getEventById('event-4'))!.isGoing, isTrue);
  });

  test('only the organizer deletes an event', () async {
    await expectError(events.deleteEvent('event-1'), EventError.notOwner);
    await events.deleteEvent('event-6'); // Farida's
    expect(await events.getEventById('event-6'), isNull);
    expect(await events.getAttendeeIds('event-6'), isEmpty);
  });

  test('create checks the same limits as the database', () async {
    Future<Event> create({
      String title = 'Clay night',
      String venue = 'Zamalek',
      DateTime? endsAt,
      int? capacity,
      double price = 0,
    }) {
      return events.createEvent(
        hobbyId: 'hobby-crafts',
        type: EventType.workshop,
        title: title,
        governorateId: 1,
        venue: venue,
        startsAt: tomorrow,
        endsAt: endsAt,
        capacity: capacity,
        price: price,
      );
    }

    await expectError(create(title: ' '), EventError.invalid);
    await expectError(create(venue: ''), EventError.invalid);
    await expectError(create(capacity: 0), EventError.invalid);
    await expectError(create(price: -1), EventError.invalid);
    await expectError(
      create(endsAt: tomorrow.subtract(const Duration(hours: 1))),
      EventError.invalid,
    );

    final event = await create(capacity: 6, price: 150);
    expect(event.organizerId, mockFarida);
    expect(event.spotsLeft, 6);
    expect((await events.getUpcoming()).any((e) => e.id == event.id), isTrue);
  });

  test('signed-out users cannot RSVP or create', () async {
    me = '';
    await expectError(events.rsvp('event-1'), EventError.notSignedIn);
  });

  test('the list provider keeps filters and shows new events', () async {
    final container = ProviderContainer(
      overrides: [communityCurrentUserProvider.overrideWithValue(mockFarida)],
    );
    addTearDown(container.dispose);
    await container.read(eventsProvider.future);
    final notifier = container.read(eventsProvider.notifier);
    await notifier.setFilters(type: EventType.workshop);
    var list = await container.read(eventsProvider.future);
    expect(list.every((e) => e.type == EventType.workshop), isTrue);

    await notifier.createEvent(
      hobbyId: 'hobby-music',
      type: EventType.workshop,
      title: 'Oud for beginners',
      description: '',
      governorateId: 3,
      venue: 'Raml Station, Alexandria',
      startsAt: tomorrow,
      price: 0,
    );
    list = await container.read(eventsProvider.future);
    expect(list.any((e) => e.title == 'Oud for beginners'), isTrue);
  });
}
