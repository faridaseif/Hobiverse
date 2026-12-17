import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/community/presentation/providers/community_session_provider.dart';
import 'package:hobiverse/features/community/presentation/screens/community_member_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/follow_list_screen.dart';
import 'package:hobiverse/features/community/presentation/widgets/follow_button.dart';
import 'package:hobiverse/features/community/presentation/widgets/post_tile.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

// Sample follows: Farida → Salma, Farida → Omar, Salma → Farida,
// Nour → Farida, Omar → Salma, Mariam → Salma.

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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  testWidgets('unfollow and follow again from a member page', (tester) async {
    await tester.pumpWidget(
      app(const CommunityMemberScreen(userId: mockSalma)),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 followers'), findsOneWidget);
    expect(find.text('1 following'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
    expect(find.byType(PostTile), findsWidgets); // Salma's posts

    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.text('You unfollowed Salma.'), findsOneWidget);
    expect(find.text('2 followers'), findsOneWidget);

    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text("You're following Salma."), findsOneWidget);
    expect(find.text('3 followers'), findsOneWidget);
  });

  testWidgets('your own page has no Follow button', (tester) async {
    await tester.pumpWidget(
      app(const CommunityMemberScreen(userId: mockFarida)),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 followers'), findsOneWidget);
    expect(find.text('2 following'), findsOneWidget);
    expect(find.text('Follow'), findsNothing);
    expect(find.text('Following'), findsNothing);
  });

  testWidgets('a new member shows zero counts and no posts', (tester) async {
    // Every sample user has posts, so use someone who just signed up.
    await tester.pumpWidget(
      app(const CommunityMemberScreen(userId: 'user-new')),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 followers'), findsOneWidget);
    expect(find.text('0 following'), findsOneWidget);
    expect(find.text("user-new hasn't posted yet."), findsOneWidget);
    expect(find.byType(PostTile), findsNothing);
    expect(find.text('Follow'), findsOneWidget);
  });

  testWidgets('follower and following lists', (tester) async {
    await tester.pumpWidget(
      app(const CommunityMemberScreen(userId: mockSalma)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 followers'));
    await tester.pumpAndSettle();

    expect(find.byType(FollowListScreen), findsOneWidget);
    expect(find.text('Mariam'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);
    expect(find.text('You'), findsOneWidget); // Farida

    await tester.tap(find.widgetWithText(Tab, 'Following'));
    await tester.pumpAndSettle();
    expect(find.text('You'), findsOneWidget); // Salma follows Farida only
    expect(find.text('Mariam'), findsNothing);

    // Tapping a person opens their page.
    await tester.tap(find.widgetWithText(Tab, 'Followers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Omar'));
    await tester.pumpAndSettle();
    expect(find.text('Cheap padel courts in New Cairo'), findsOneWidget);
  });

  testWidgets('empty lists say so', (tester) async {
    await tester.pumpWidget(app(const FollowListScreen(userId: mockYoussef)));
    await tester.pumpAndSettle();
    expect(find.text('No followers yet.'), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, 'Following'));
    await tester.pumpAndSettle();
    expect(find.text('Not following anyone yet.'), findsOneWidget);
  });

  testWidgets('follow a member from the Members tab', (tester) async {
    // Crochet members: Salma, Farida, Nour.
    await tester
        .pumpWidget(app(const CommunityScreen(hobbyId: 'hobby-crochet')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    expect(find.byType(FollowButton), findsNWidgets(2)); // not on yourself
    expect(find.text('Following'), findsOneWidget); // Salma
    await tester.tap(find.text('Follow')); // Nour
    await tester.pumpAndSettle();
    expect(find.text("You're following Nour."), findsOneWidget);
    expect(find.text('Following'), findsNWidgets(2));
  });

  testWidgets('tapping a post author opens their page', (tester) async {
    await tester.pumpWidget(app(const CommunityScreen(hobbyId: 'hobby-music')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nour'));
    await tester.pumpAndSettle();
    expect(find.byType(CommunityMemberScreen), findsOneWidget);
    expect(find.text('1 following'), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('follow pages fit a small dark phone in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app(
        const CommunityMemberScreen(userId: mockSalma),
        locale: Locale(locale),
        themeMode: ThemeMode.dark,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(app(
        const FollowListScreen(userId: mockSalma),
        locale: Locale(locale),
        themeMode: ThemeMode.dark,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
