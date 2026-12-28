// M2 regression pass: every community and events screen in English and
// Arabic, light and dark, on a small phone; loading, empty, error and
// "deleted" states; readable accent colors; matching translations.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/community/data/models/post.dart';
import 'package:hobiverse/features/community/data/repositories/mock_community_store.dart';
import 'package:hobiverse/features/community/data/repositories/mock_posts_repository.dart';
import 'package:hobiverse/features/community/presentation/providers/community_repository_providers.dart';
import 'package:hobiverse/features/community/presentation/providers/community_session_provider.dart';
import 'package:hobiverse/features/community/presentation/screens/communities_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_member_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/create_post_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/follow_list_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/community/presentation/widgets/community_colors.dart';
import 'package:hobiverse/features/events/data/models/event.dart';
import 'package:hobiverse/features/events/data/repositories/mock_events_repository.dart';
import 'package:hobiverse/features/events/presentation/providers/events_repository_provider.dart';
import 'package:hobiverse/features/events/presentation/screens/create_event_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/events_screen.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// Posts that cannot be loaded, as if the network were down.
class FailingPostsRepository extends MockPostsRepository {
  FailingPostsRepository() : super(MockCommunityStore(), () => mockFarida);

  @override
  Future<Post?> getPostById(String postId) async => throw Exception('offline');
}

/// Events that cannot be loaded, as if the network were down.
class FailingEventsRepository extends MockEventsRepository {
  FailingEventsRepository() : super(() => mockFarida);

  @override
  Future<Event?> getEventById(String eventId) async =>
      throw Exception('offline');
}

/// The app showing [home] as Farida, with any repository [overrides].
Widget app(
  Widget home, {
  Locale? locale,
  ThemeMode themeMode = ThemeMode.light,
  MockPostsRepository? posts,
  MockEventsRepository? events,
}) {
  return ProviderScope(
    overrides: [
      communityCurrentUserProvider.overrideWithValue(mockFarida),
      if (posts != null) postsRepositoryProvider.overrideWithValue(posts),
      if (events != null) eventsRepositoryProvider.overrideWithValue(events),
    ],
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

/// Every M2 screen, by name.
final screens = <String, Widget>{
  'communities': const CommunitiesScreen(),
  'community': const CommunityScreen(hobbyId: 'hobby-photography'),
  'question post': const PostDetailsScreen(postId: 'post-2'),
  'showcase post': const PostDetailsScreen(postId: 'post-1'),
  'new post': const CreatePostScreen(hobbyId: 'hobby-crochet'),
  'member page': const CommunityMemberScreen(userId: mockSalma),
  'follow lists': const FollowListScreen(userId: mockFarida),
  'events': const EventsScreen(),
  'full event': const EventDetailsScreen(eventId: 'event-4'),
  'create event': const CreateEventScreen(),
};

/// The contrast ratio of two colors (text needs 4.5:1).
double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

/// The strings of one .arb file.
Map<String, dynamic> readArb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  for (final locale in ['en', 'ar']) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('all M2 screens fit a small phone: $locale ${mode.name}',
          (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        for (final entry in screens.entries) {
          await tester.pumpWidget(
            app(entry.value, locale: Locale(locale), themeMode: mode),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: entry.key);
        }
      });
    }
  }

  testWidgets('screens show a spinner while loading', (tester) async {
    await tester.pumpWidget(app(const EventsScreen()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a deleted post or event says so', (tester) async {
    // Notifications can point to things that were deleted since.
    await tester.pumpWidget(app(const PostDetailsScreen(postId: 'gone')));
    await tester.pumpAndSettle();
    expect(find.text('This post was deleted.'), findsOneWidget);

    await tester.pumpWidget(app(const EventDetailsScreen(eventId: 'gone')));
    await tester.pumpAndSettle();
    expect(find.text('This event was cancelled.'), findsOneWidget);
  });

  testWidgets('a failed post load shows Try again', (tester) async {
    await tester.pumpWidget(app(
      const PostDetailsScreen(postId: 'post-2'),
      posts: FailingPostsRepository(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a failed event load can be retried', (tester) async {
    await tester.pumpWidget(app(
      const EventDetailsScreen(eventId: 'event-1'),
      events: FailingEventsRepository(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong.'), findsOneWidget); // still down
  });

  testWidgets('accent colors are readable on cards in both themes',
      (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      late BuildContext context;
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Builder(builder: (c) {
          context = c;
          return const SizedBox();
        }),
      ));
      await tester.pumpAndSettle(); // let the theme change finish
      final card = theme.colorScheme.surfaceContainerLowest;
      expect(contrast(CommunityColors.positive(context), card),
          greaterThanOrEqualTo(4.5),
          reason: 'positive on ${theme.brightness.name} card');
      expect(contrast(CommunityColors.liked(context), card),
          greaterThanOrEqualTo(4.5),
          reason: 'liked on ${theme.brightness.name} card');
      expect(contrast(theme.colorScheme.error, card), greaterThanOrEqualTo(4.5),
          reason: 'Full on ${theme.brightness.name} card');
    }
  });

  test('English and Arabic have the same strings and placeholders', () {
    final en = readArb('lib/l10n/app_en.arb');
    final ar = readArb('lib/l10n/app_ar.arb');
    Set<String> keys(Map<String, dynamic> arb) =>
        arb.keys.where((key) => !key.startsWith('@')).toSet();
    expect(keys(ar), keys(en));
    for (final key in keys(en)) {
      final info = en['@$key'] as Map<String, dynamic>? ?? {};
      final names = info['placeholders'] as Map<String, dynamic>? ?? {};
      for (final name in names.keys) {
        expect(ar[key], contains('{$name'), reason: key);
      }
    }
  });
}
