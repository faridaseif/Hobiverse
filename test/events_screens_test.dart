import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/community/presentation/providers/community_session_provider.dart';
import 'package:hobiverse/features/events/presentation/screens/create_event_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/events_screen.dart';
import 'package:hobiverse/features/events/presentation/widgets/event_card.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// The app showing [home], signed in as Farida unless [user] is given.
Widget app(
  Widget home, {
  String user = mockFarida,
  Locale? locale,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return ProviderScope(
    overrides: [communityCurrentUserProvider.overrideWithValue(user)],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: appDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

/// A tall phone, so the whole details page is built and tappable.
void useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the list starts with the soonest event', (tester) async {
    await tester.pumpWidget(app(const EventsScreen()));
    await tester.pumpAndSettle();
    final first = tester.widget<EventCard>(find.byType(EventCard).first);
    expect(first.event.title, 'FIFA night');
    expect(find.text('LEGO build-off'), findsNothing); // in the past
  });

  testWidgets('filter by type and governorate, then clear', (tester) async {
    await tester.pumpWidget(app(const EventsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Workshops'));
    await tester.pumpAndSettle();
    expect(find.text('FIFA night'), findsNothing);

    await tester.tap(find.text('All Egypt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alexandria').last);
    await tester.pumpAndSettle();
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Sourdough basics'), findsOneWidget);
    expect(find.text('Full'), findsOneWidget);

    await tester.tap(find.text('Alexandria').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giza').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meetups'));
    await tester.pumpAndSettle();
    expect(find.text('No upcoming events match your filters.'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.byType(EventCard), findsWidgets);
    expect(find.text('Sourdough basics'), findsNothing); // a workshop
  });

  testWidgets('RSVP, see yourself in the list, then cancel', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app(const EventDetailsScreen(eventId: 'event-7')));
    await tester.pumpAndSettle();
    expect(find.text('Organized by Omar Khaled'), findsOneWidget);
    expect(find.text('0 of 8 places taken'), findsOneWidget);
    expect(find.text('Nobody is going yet. Be the first!'), findsOneWidget);

    await tester.tap(find.text("I'm going"));
    await tester.pumpAndSettle();
    expect(find.text('See you there!'), findsOneWidget);
    expect(find.text('1 of 8 places taken'), findsOneWidget);
    expect(find.text("You're going"), findsOneWidget);
    expect(find.text('You'), findsOneWidget);

    await tester.tap(find.text('Cancel my RSVP'));
    await tester.pumpAndSettle();
    expect(find.text('Your RSVP was cancelled.'), findsOneWidget);
    expect(find.text("I'm going"), findsOneWidget);
  });

  testWidgets('a full event cannot be joined', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app(const EventDetailsScreen(eventId: 'event-4')));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 places taken'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('the organizer cancels the event', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app(const EventsScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sketching the Pyramids'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Away from the "Create event" button at the bottom.
    await tester.ensureVisible(find.text('Sketching the Pyramids'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sketching the Pyramids'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel event'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Event cancelled.'), findsOneWidget);
    expect(find.byType(EventDetailsScreen), findsNothing);
    expect(find.text('Sketching the Pyramids'), findsNothing);
  });

  testWidgets('others can report but not cancel', (tester) async {
    await tester.pumpWidget(app(const EventDetailsScreen(eventId: 'event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Cancel event'), findsNothing);
  });

  testWidgets('the create form checks required fields', (tester) async {
    await tester.pumpWidget(app(const CreateEventScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Publish event'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Places (optional)'), '0');
    await tester.tap(find.text('Publish event'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a whole number above 0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Hobby'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Choose one'), findsWidgets);
    expect(find.text('Required'), findsWidgets);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('event pages fit a small dark phone in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final home in const [
        EventsScreen(),
        EventDetailsScreen(eventId: 'event-1'),
        CreateEventScreen(),
      ]) {
        await tester.pumpWidget(app(
          home,
          locale: Locale(locale),
          themeMode: ThemeMode.dark,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
