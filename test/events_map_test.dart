import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/events/data/models/event.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_data.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_repository.dart';
import 'package:hobiverse/features/events/presentation/providers/events_map_provider.dart';
import 'package:hobiverse/features/events/presentation/screens/create_event_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/events_map_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/pick_place_screen.dart';
import 'package:hobiverse/features/events/presentation/widgets/event_card.dart';
import 'package:hobiverse/features/location/data/models/geo_point.dart';
import 'package:hobiverse/features/location/data/services/address_service.dart';
import 'package:hobiverse/features/location/data/services/location_service.dart';
import 'package:hobiverse/features/location/data/services/mock_location_service.dart';
import 'package:hobiverse/features/location/data/services/nominatim_address_service.dart';
import 'package:hobiverse/features/location/presentation/providers/location_providers.dart';
import 'package:hobiverse/features/location/presentation/widgets/app_map.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// A phone that refuses to say where it is.
class DeniedLocationService extends MockLocationService {
  @override
  Future<GeoPoint> getPosition() async => throw LocationDeniedException();
}

/// No internet for the address.
class BrokenAddressService implements AddressService {
  @override
  Future<String?> addressOf(GeoPoint point, String languageCode) async =>
      throw Exception('no internet');
}

/// Event pins, the nearby map, the pin picker and address lookup.
void main() {
  const cairo = GeoPoint(lat: 30.04, lng: 31.24);

  /// Shows [screen] on a phone.
  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    LocationService? location,
    AddressService? address,
    String language = 'en',
    Size size = const Size(400, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        if (location != null)
          locationServiceProvider.overrideWithValue(location),
        if (address != null) addressServiceProvider.overrideWithValue(address),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: Locale(language),
        localizationsDelegates: appDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: screen,
      ),
    ));
    await tester.pumpAndSettle();
  }

  group('distance', () {
    test('is measured in kilometres', () {
      const alexandria = GeoPoint(lat: 31.20, lng: 29.92);
      expect(cairo.distanceTo(cairo), 0);
      expect(cairo.distanceTo(alexandria), closeTo(180, 5));
    });

    test('keeps the events inside the circle, nearest first', () {
      final events = mockEvents(DateTime(2030));
      final near =
          eventsInArea(events, const MapArea(center: cairo, radiusKm: 5));
      expect(near.map((e) => e.id), contains('event-2'));
      expect(near.map((e) => e.id), isNot(contains('event-4'))); // Alexandria
      expect(near.map((e) => e.id), isNot(contains('event-7'))); // 24 km
      final all = eventsInArea(events, const MapArea(center: cairo));
      final distances = [for (final e in all) e.point!.distanceTo(cairo)];
      expect(distances, [...distances]..sort());
      // An event without a pin can't be on a map.
      expect(all.every((e) => e.point != null), isTrue);
      expect(all.length, lessThan(events.length));
    });
  });

  test('a pin is saved with the event, changed and removed', () async {
    final repository = MockEventsRepository(() => 'user-salma');
    Future<Event> update(String id, double? lat, double? lng) =>
        repository.updateEvent(id,
            hobbyId: 'hobby-art',
            type: EventType.meetup,
            title: 'Sketching',
            governorateId: 1,
            venue: 'Zamalek',
            lat: lat,
            lng: lng,
            startsAt: DateTime.now().add(const Duration(days: 2)));
    final made = await repository.createEvent(
        hobbyId: 'hobby-art',
        type: EventType.meetup,
        title: 'Sketching',
        governorateId: 1,
        venue: 'Zamalek',
        lat: 30.06,
        lng: 31.22,
        startsAt: DateTime.now().add(const Duration(days: 2)));
    expect(made.point!.lat, 30.06);
    expect(Event.fromMap(made.toMap()).point!.lng, 31.22);
    expect((await update(made.id, 30.07, 31.23)).point!.lat, 30.07);
    expect((await update(made.id, null, null)).point, isNull);
  });

  group('address lookup', () {
    test('asks once, says who it is and shortens the answer', () async {
      late http.Request sent;
      final service = NominatimAddressService(client: MockClient((r) async {
        sent = r;
        return http.Response.bytes(
            utf8.encode(jsonEncode({
              'name': 'دار الأوبرا',
              'address': {
                'road': 'شارع التحرير',
                'suburb': 'الزمالك',
                'city': 'القاهرة',
                'country': 'مصر',
              },
            })),
            200);
      }));
      final address = await service.addressOf(cairo, 'ar');
      expect(address, 'دار الأوبرا، شارع التحرير، الزمالك، القاهرة');
      expect(sent.url.host, 'nominatim.openstreetmap.org');
      expect(sent.url.queryParameters['accept-language'], 'ar');
      expect(sent.headers['User-Agent'], contains('hobiverse'));
    });

    test('has no address in the desert, and reports a failure', () async {
      final nowhere = NominatimAddressService(
          client: MockClient((_) async =>
              http.Response('{"error":"Unable to geocode"}', 200)));
      expect(await nowhere.addressOf(cairo, 'en'), isNull);
      final broken = NominatimAddressService(
          client: MockClient((_) async => http.Response('', 503)));
      expect(broken.addressOf(cairo, 'en'), throwsException);
    });
  });

  testWidgets('tapping a pin shows its event, and that opens it',
      (tester) async {
    await open(tester, const EventsMapScreen());
    expect(find.byType(EventCard), findsNothing);
    await tester.tap(find.byTooltip('Sketching the Pyramids'),
        warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.textContaining('km away'), findsOneWidget);
    // The card doesn't cover the pin.
    expect(
      tester.getBottomLeft(find.byTooltip('Sketching the Pyramids')).dy,
      lessThan(tester.getTopLeft(find.textContaining('km away')).dy),
    );
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
  });

  testWidgets('a distance hides the events that are too far', (tester) async {
    await open(tester, const EventsMapScreen(),
        location: MockLocationService());
    await tester.tap(find.byTooltip('Use my location'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Padel mixer'), findsOneWidget);
    await tester.tap(find.text('Within 5 km'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Padel mixer'), findsNothing);
    expect(find.byTooltip('Plant swap at Al-Azhar Park'), findsOneWidget);
  });

  testWidgets('without permission the governorate menu still works',
      (tester) async {
    await open(tester, const EventsMapScreen(),
        location: DeniedLocationService());
    await tester.tap(find.byTooltip('Use my location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Allow Hobiverse'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alexandria').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Within 10 km'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Within 10 km'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Sourdough basics'), findsOneWidget);
    expect(find.byTooltip('FIFA night'), findsNothing);
  });

  testWidgets('a wide window lists the events beside the map', (tester) async {
    await open(tester, const EventsMapScreen(),
        size: const Size(1280, 800), language: 'ar');
    expect(find.byType(EventCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the form gets the pin and its address', (tester) async {
    await open(tester, const CreateEventScreen(), size: const Size(400, 2000));
    await tester.tap(find.text('Pin the place on the map (optional)'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byType(AppMap)));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this place'));
    await tester.pumpAndSettle();
    expect(find.byType(PickPlaceScreen), findsNothing);
    expect(find.text('Pinned on the map'), findsOneWidget);
    expect(find.text('26th of July St, Zamalek'), findsWidgets);
    await tester.tap(find.byTooltip('Remove the pin'));
    await tester.pumpAndSettle();
    expect(find.text('Pin the place on the map (optional)'), findsOneWidget);
  });

  testWidgets('a pin works without internet for the address', (tester) async {
    await open(tester, const CreateEventScreen(),
        size: const Size(400, 2000), address: BrokenAddressService());
    await tester.tap(find.text('Pin the place on the map (optional)'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byType(AppMap)));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this place'));
    await tester.pumpAndSettle();
    expect(find.text('Pinned on the map'), findsOneWidget);
  });
}
