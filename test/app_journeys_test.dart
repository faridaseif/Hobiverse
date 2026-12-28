import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/app.dart';
import 'package:hobiverse/features/auth/presentation/screens/login_screen.dart';
import 'package:hobiverse/features/chat/presentation/screens/chat_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_member_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/feed/presentation/screens/feed_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Whole journeys through the real app: router, tabs and every feature, on the
/// mock data. Each one crosses at least two members' features.
void main() {
  // Starts the app on a tall phone, so long pages fit.
  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: HobiverseApp()));
    await tester.pumpAndSettle();
  }

  // Scrolls to the first match, taps it and waits.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  // Opens a tab of the bottom bar.
  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(name),
    ));
    await tester.pumpAndSettle();
  }

  // Goes back with the top bar's arrow.
  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
  }

  // Types into the field with this label or hint.
  Future<void> type(WidgetTester tester, String field, String text) async {
    await tester.enterText(find.widgetWithText(TextFormField, field), text);
    await tester.pump();
  }

  // Writes a comment or message and sends it. The field empties when it worked.
  Future<void> send(WidgetTester tester, String text) async {
    await tester.pump(const Duration(seconds: 5)); // earlier message bar
    await tester.pumpAndSettle();
    final field = find.byType(TextField).last;
    await tester.enterText(field, text);
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
  }

  testWidgets('log out, sign up, pick a hobby, then log back in',
      (tester) async {
    await start(tester);
    await tab(tester, 'Profile');
    await tap(tester, find.text('Log out'));
    await tap(tester, find.widgetWithText(TextButton, 'Log out'));
    expect(find.byType(LoginScreen), findsOneWidget);

    await tap(tester, find.text('New here? Create an account'));
    await tap(tester, find.text('Create account').last);
    expect(find.text('Join Hobiverse'), findsOneWidget); // empty: refused
    await type(tester, 'Full name', 'Nada Ali');
    await type(tester, 'Username', 'nada');
    await type(tester, 'Email', 'nada@hobiverse.test');
    await type(tester, 'Password', 'secret12');
    await type(tester, 'Confirm password', 'secret12');
    await tap(tester, find.text('Create account').last);
    expect(find.byType(FeedScreen), findsOneWidget);

    await tap(tester, find.text('Pick hobbies'));
    await tap(tester, find.text('LEGO'));
    await tap(tester, find.text('Next'));
    expect(find.text('Your communities'), findsOneWidget);

    await tab(tester, 'Profile');
    expect(find.text('Nada Ali'), findsOneWidget);
    expect(find.text('0 followers'), findsOneWidget);
    await tap(tester, find.text('Log out'));
    await tap(tester, find.widgetWithText(TextButton, 'Log out'));

    await type(tester, 'Email', 'farida@hobiverse.test');
    await type(tester, 'Password', 'password123');
    await tap(tester, find.text('Log in'));
    await tab(tester, 'Profile');
    expect(find.text('Farida Seif'), findsOneWidget); // not Nada's data
  });

  testWidgets('join a community, open it from the feed and post',
      (tester) async {
    await start(tester);
    expect(find.text('Gaming'), findsNothing);
    await tab(tester, 'Communities');
    final gaming = find.ancestor(
      of: find.text('Gaming'),
      matching: find.byType(Card),
    );
    await tap(tester, find.descendant(of: gaming, matching: find.text('Join')));
    await tab(tester, 'Feed');
    await tap(tester, find.text('Gaming'));
    expect(find.byType(CommunityScreen), findsOneWidget);

    await tap(tester, find.text('New post'));
    await type(tester, 'Title (optional)', 'Retro night');
    await type(tester, 'What do you want to share?', 'Bring your old consoles');
    await tap(tester, find.text('Post'));
    await back(tester);

    await tap(tester, find.text('Retro night')); // now in the feed
    expect(find.byType(PostDetailsScreen), findsOneWidget);
    await send(tester, 'I have a PS1!');
    expect(find.text('I have a PS1!'), findsOneWidget);
    await back(tester);
    expect(find.byType(FeedScreen), findsOneWidget);
  });

  testWidgets('RSVP from the feed, then see it in My events', (tester) async {
    await start(tester);
    await tap(tester, find.text('Plant swap at Al-Azhar Park'));
    await tap(tester, find.text("I'm going"));
    expect(find.text('Cancel my RSVP'), findsOneWidget);
    await back(tester);
    await tab(tester, 'Profile');
    await tap(tester, find.text('My events'));
    expect(find.text('Plant swap at Al-Azhar Park'), findsOneWidget);
  });

  testWidgets('from an item to its seller, follow, then message',
      (tester) async {
    await start(tester);
    await tap(tester, find.text('Pothos cuttings')); // Nour's
    await tap(tester, find.text('Follow'));
    expect(find.text('Following'), findsOneWidget);
    await tap(tester, find.text('Nour Hassan'));
    expect(find.byType(CommunityMemberScreen), findsOneWidget);
    expect(find.text('1 follower'), findsOneWidget);
    await tap(tester, find.text('Message'));
    expect(find.byType(ChatScreen), findsOneWidget);
    await send(tester, 'Hi Nour!');
    expect(find.text('Hi Nour!'), findsOneWidget);
    await back(tester);
    await back(tester);
    await back(tester);

    await tab(tester, 'Messages'); // the new chat is in the list
    expect(find.text('Nour Hassan'), findsOneWidget);
    await tab(tester, 'Profile');
    expect(find.text('3 following'), findsOneWidget);
  });

  testWidgets('a new name shows on your posts, and Arabic is one tap away',
      (tester) async {
    await start(tester);
    await tab(tester, 'Profile');
    await tap(tester, find.byTooltip('Edit profile'));
    await type(tester, 'Full name', 'Farida Samir');
    await tap(tester, find.text('Save changes'));
    expect(find.text('Farida Samir'), findsOneWidget);
    await tab(tester, 'Feed');
    expect(find.textContaining('Farida Samir'), findsWidgets);
    expect(find.textContaining('Farida Seif'), findsNothing);

    await tab(tester, 'Profile');
    await tap(tester, find.text('العربية'));
    expect(find.text('Profile'), findsNothing);
    expect(
      Directionality.of(tester.element(find.text('Farida Samir'))),
      TextDirection.rtl,
    );
    await tap(tester, find.text('English'));
    expect(find.text('My events'), findsOneWidget);
  });
}
