import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/widgets/pill_switcher.dart';
import 'package:hobiverse/core/widgets/post_card.dart';
import 'package:hobiverse/features/discovery/presentation/screens/discover_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/hobby_guide_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/starter_kit_screen.dart';
import 'package:hobiverse/features/feed/presentation/screens/feed_screen.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/marketplace_repository_provider.dart';
import 'package:hobiverse/features/onboarding/data/repositories/mock_user_hobbies_repository.dart';
import 'package:hobiverse/features/onboarding/presentation/providers/my_hobbies_provider.dart';
import 'package:hobiverse/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget app(
  Widget home, {
  Locale? locale,
  MockUserHobbiesRepository? hobbies,
}) {
  return ProviderScope(
    overrides: [
      marketplaceRepositoryProvider
          .overrideWithValue(MockMarketplaceRepository()),
      if (hobbies != null)
        userHobbiesRepositoryProvider.overrideWithValue(hobbies),
    ],
    child: MaterialApp(
      locale: locale,
      // The same delegates as lib/app.dart, so Arabic works.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

/// A tall phone screen, so the grids and lists fit like on a device.
void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('onboarding saves the picked hobbies', (tester) async {
    usePhone(tester);
    final hobbies = MockUserHobbiesRepository(currentUser: () => 'new-user');
    var done = false;
    await tester.pumpWidget(app(
      OnboardingScreen(onDone: () => done = true),
      hobbies: hobbies,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Nothing picked yet'), findsOneWidget);

    await tester.tap(find.text('Baking'));
    await tester.tap(find.text('Plants'));
    await tester.pump();
    expect(find.text('2 hobbies picked'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    expect(await hobbies.getMyHobbyIds(), ['hobby-baking', 'hobby-plants']);
  });

  testWidgets('discover filters guides by level and opens one', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(app(const DiscoverScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Photography'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(PillSwitcher),
      matching: find.text('Easy'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Photography'), findsNothing); // photography is medium
    expect(find.text('Crochet'), findsOneWidget);

    await tester.tap(find.text('Crochet'));
    await tester.pumpAndSettle();
    expect(find.byType(HobbyGuideScreen), findsOneWidget);
    expect(find.text('First steps'), findsOneWidget);
  });

  testWidgets('the starter kit is built from marketplace listings',
      (tester) async {
    usePhone(tester);
    await tester.pumpWidget(app(
      const StarterKitScreen(initialHobbyId: 'hobby-music'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Your kit will appear here.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '5000');
    await tester.tap(find.text('Build my kit'));
    await tester.pumpAndSettle();
    expect(find.text('Found on the marketplace'), findsOneWidget);
    expect(find.text('Yamaha F310 acoustic guitar'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '0');
    await tester.tap(find.text('Build my kit'));
    await tester.pump();
    expect(find.text('Enter a budget above 0'), findsOneWidget);
  });

  testWidgets('the feed shows the sections for Farida', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(app(const FeedScreen()));
    await tester.pumpAndSettle();
    expect(find.text('For you'), findsOneWidget);
    expect(find.text('Tell us what you love'), findsNothing);
    await tester.scrollUntilVisible(
      find.byType(PostCard).first,
      300,
      scrollable: find.byType(Scrollable).first, // the page, not a row
    );
    expect(find.byType(PostCard), findsWidgets);
  });

  testWidgets('a new user is asked to pick hobbies, also in Arabic',
      (tester) async {
    usePhone(tester);
    await tester.pumpWidget(app(
      const FeedScreen(),
      locale: const Locale('ar'),
      hobbies: MockUserHobbiesRepository(currentUser: () => 'new-user'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('قولنا بتحب إيه'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
