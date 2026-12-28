import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/community/data/models/community.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_repository.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_store.dart';
import 'package:hobiverse/features/community/presentation/providers/community_repository_providers.dart';
import 'package:hobiverse/features/community/presentation/screens/communities_screen.dart';
import 'package:hobiverse/features/community/presentation/widgets/community_card.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/onboarding/data/repositories/mock_user_hobbies_repository.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// A mock whose community list can be made to fail.
class FailingCommunityRepository extends MockCommunityRepository {
  FailingCommunityRepository()
      : super(
          MockCommunityStore(),
          MockUserHobbiesRepository(),
          () => mockFarida,
        );

  bool fail = true;

  @override
  Future<List<Community>> getCommunities({String? searchText}) {
    if (fail) throw Exception('offline');
    return super.getCommunities(searchText: searchText);
  }
}

Widget app({
  Locale? locale,
  ThemeMode themeMode = ThemeMode.light,
  MockCommunityRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      if (repository != null)
        communityRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: appDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CommunitiesScreen(),
    ),
  );
}

void main() {
  testWidgets('shows all ten communities', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byType(CommunityCard), findsNWidgets(10));
  });

  testWidgets('search with no results shows the empty state', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No communities match your search.'), findsOneWidget);
  });

  testWidgets('join from a card, then see it under Joined', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'lego');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.text('You joined LEGO.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Joined').first);
    await tester.pumpAndSettle();
    // Farida's sample memberships (art, crochet, photography, plants) + LEGO.
    expect(find.byType(CommunityCard), findsNWidgets(5));
  });

  testWidgets('opens a community with its tabs', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'photo');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Photography'));
    await tester.pumpAndSettle();

    expect(find.text('Posts'), findsOneWidget);
    expect(find.text('3 members'), findsOneWidget);
    // Photography has only a question, so the Posts tab is empty.
    expect(find.text('No posts yet. Be the first to share!'), findsOneWidget);

    await tester.tap(find.text('Questions'));
    await tester.pumpAndSettle();
    expect(find.text('Best beginner lens under 8,000 EGP?'), findsOneWidget);

    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    expect(find.text('Omar Khaled'), findsOneWidget);
    expect(find.text('You'), findsOneWidget); // Farida is a member
  });

  testWidgets('leaving from the details updates the members tab',
      (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'plants');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plants'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    expect(find.text('You'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Joined'));
    await tester.pumpAndSettle();
    expect(find.text('You left Plants.'), findsOneWidget);
    expect(find.text('You'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Join'), findsOneWidget);
  });

  testWidgets('error state retries', (tester) async {
    final repository = FailingCommunityRepository();
    await tester.pumpWidget(app(repository: repository));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong.'), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(CommunityCard), findsNWidgets(10));
  });

  for (final locale in ['en', 'ar']) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('fits a small phone in $locale ${mode.name}', (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(app(locale: Locale(locale), themeMode: mode));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byType(CommunityCard).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
