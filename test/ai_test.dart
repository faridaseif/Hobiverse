import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/ai/data/models/ai_exception.dart';
import 'package:hobiverse/features/ai/data/models/hobby_answers.dart';
import 'package:hobiverse/features/ai/data/models/kit_plan.dart';
import 'package:hobiverse/features/ai/data/models/translated_text.dart';
import 'package:hobiverse/features/ai/data/repositories/ai_repository.dart';
import 'package:hobiverse/features/ai/data/repositories/mock_ai_repository.dart';
import 'package:hobiverse/features/ai/data/repositories/supabase_ai_repository.dart';
import 'package:hobiverse/features/ai/presentation/providers/ai_providers.dart';
import 'package:hobiverse/features/ai/presentation/widgets/shown_text.dart';
import 'package:hobiverse/features/checklists/presentation/screens/checklist_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/discovery/presentation/providers/kit_planner_provider.dart';
import 'package:hobiverse/features/discovery/presentation/screens/discover_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/hobby_finder_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/hobby_guide_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/kit_planner_screen.dart';
import 'package:hobiverse/features/discovery/presentation/widgets/hobby_match_card.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/listing_details_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/widgets/marketplace_card.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Translation, the hobby finder and the kit planner.
void main() {
  late MockAiRepository ai;
  setUp(() => ai = MockAiRepository());

  /// Shows [screen] on a tall phone.
  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    String language = 'en',
  }) async {
    tester.view.physicalSize = const Size(420, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [aiRepositoryProvider.overrideWithValue(ai)],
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

  /// Taps something, scrolling to it first.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('translation', () {
    test('is offered only for the other language', () {
      expect(needsTranslation('Hello there', 'ar'), isTrue);
      expect(needsTranslation('Hello there', 'en'), isFalse);
      expect(needsTranslation('كاميرا كانون EOS للبيع', 'en'), isTrue);
      expect(needsTranslation('كاميرا كانون EOS للبيع', 'ar'), isFalse);
      expect(needsTranslation('123 🎉', 'ar'), isFalse);
    });

    testWidgets('of a post switches to the original and back', (tester) async {
      await open(tester, const PostDetailsScreen(postId: 'post-1'),
          language: 'ar');
      final button = find.text('شوف الترجمة').first;
      await tap(tester, button);
      expect(find.text('نص مترجم بالمصري'), findsOneWidget);
      await tap(tester, find.text('شوف الأصل'));
      expect(find.text('نص مترجم بالمصري'), findsNothing);
      await tap(tester, find.text('شوف الترجمة').first);
      expect(find.text('نص مترجم بالمصري'), findsOneWidget);
      expect(ai.calls, 1); // kept, so it is asked for once
    });

    testWidgets('of a listing covers the title and the text', (tester) async {
      await open(tester, ListingDetailsScreen(listing: mockListings().first),
          language: 'ar');
      await tap(tester, find.text('شوف الترجمة'));
      expect(find.text('عنوان مترجم'), findsOneWidget);
      expect(find.text('نص مترجم بالمصري'), findsOneWidget);
      expect(ai.calls, 1);
    });

    testWidgets('of an event covers the title and the text', (tester) async {
      await open(tester, const EventDetailsScreen(eventId: 'event-1'),
          language: 'ar');
      await tap(tester, find.text('شوف الترجمة'));
      expect(find.text('عنوان مترجم'), findsOneWidget);
      expect(find.text('نص مترجم بالمصري'), findsOneWidget);
    });

    testWidgets('is not offered to someone who reads the original',
        (tester) async {
      await open(tester, const EventDetailsScreen(eventId: 'event-1'));
      expect(find.text('See translation'), findsNothing);
    });

    testWidgets('that fails keeps the original and says why', (tester) async {
      ai.failWith = AiError.limit;
      await open(tester, const EventDetailsScreen(eventId: 'event-1'),
          language: 'ar');
      await tap(tester, find.text('شوف الترجمة'));
      expect(find.textContaining('للحد اليومي'), findsOneWidget);
      expect(find.text('شوف الترجمة'), findsOneWidget); // can be tried again
    });

    test('is asked for again after an edit', () async {
      final container = ProviderContainer(
        overrides: [aiRepositoryProvider.overrideWithValue(ai)],
      );
      addTearDown(container.dispose);
      final provider = translationProvider((TranslatedContent.post, 'p'));
      container.listen(provider, (_, __) {});
      final notifier = container.read(provider.notifier);
      await notifier.toggle('old text', 'ar');
      expect(container.read(provider).fits('new text', 'ar'), isFalse);
      await notifier.toggle('new text', 'ar');
      expect(ai.calls, 2);
      expect(container.read(provider).fits('new text', 'ar'), isTrue);
    });
  });

  group('hobby finder', () {
    testWidgets('needs an interest before it asks', (tester) async {
      await open(tester, const HobbyFinderScreen());
      await tap(tester, find.text('Find my hobbies'));
      expect(find.text('Pick at least one'), findsOneWidget);
      expect(ai.calls, 0);
    });

    testWidgets('leads from the guides to a hobby, its links and a kit',
        (tester) async {
      await open(tester, const DiscoverScreen());
      await tap(tester, find.text('Find a hobby for me'));
      await tap(tester, find.text('Being outdoors'));
      await tap(tester, find.text('Find my hobbies'));

      final cards = find.byType(HobbyMatchCard);
      expect(cards, findsNWidgets(2));
      expect(find.textContaining('noticing details'), findsOneWidget);
      expect(find.text('Suggested by AI, so it can be wrong.'), findsOneWidget);
      // Real items of that hobby, from the marketplace.
      final first = cards.first;
      expect(
        find.descendant(of: first, matching: find.byType(MarketplaceCard)),
        findsWidgets,
      );

      await tap(tester,
          find.descendant(of: first, matching: find.text('Beginner guide')));
      expect(find.byType(HobbyGuideScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester,
          find.descendant(of: first, matching: find.byType(ActionChip)).at(1));
      expect(find.byType(CommunityScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(CommunityScreen))).pop();
      await tester.pumpAndSettle();
      await tap(tester,
          find.descendant(of: first, matching: find.text('Plan my kit')));
      expect(find.byType(KitPlannerScreen), findsOneWidget);
      expect(find.text('Photography'), findsWidgets); // already picked
    });

    testWidgets('explains a failure and tries again', (tester) async {
      ai.failWith = AiError.unavailable;
      await open(tester, const HobbyFinderScreen());
      await tap(tester, find.text('Music'));
      await tap(tester, find.text('Find my hobbies'));
      expect(find.textContaining("isn't available right now"), findsOneWidget);
      ai.failWith = null;
      await tap(tester, find.text('Try again'));
      expect(find.byType(HobbyMatchCard), findsNWidgets(2));
    });
  });

  group('kit planner', () {
    test('uses real listings and prices only, once and within budget',
        () async {
      final plan = await ai.planKit(
          hobbyId: 'hobby-photography',
          level: SkillLevel.beginner,
          budget: 100000,
          language: 'en');
      final listing = mockListings().firstWhere((l) => l.id == 'listing-1');
      final twice = KitPlan(advice: '', items: [
        plan.items.first,
        PlannedItem(item: plan.items.last.item, listingIds: ['listing-1']),
      ]);
      final kit = kitFromPlan(twice, [listing],
          hobbyId: 'hobby-photography', budget: 100000);
      expect(kit.found.length, 1);
      expect(kit.total, listing.price);
      expect(kit.essentialEstimate, 3000);

      final poor = kitFromPlan(plan, [listing],
          hobbyId: 'hobby-photography', budget: 10);
      expect(poor.found, isEmpty);
      final none =
          kitFromPlan(plan, [], hobbyId: 'hobby-photography', budget: 100000);
      expect(none.found, isEmpty); // "made-up" and sold ids are ignored
    });

    testWidgets('plans a kit and saves it as an editable checklist',
        (tester) async {
      await open(
        tester,
        const KitPlannerScreen(
          initialHobbyId: 'hobby-photography',
          initialBudget: 50000,
        ),
      );
      await tap(tester, find.text('Plan my kit'));
      expect(find.text('Start with a used lens.'), findsOneWidget);
      expect(find.byType(MarketplaceCard), findsOneWidget);
      expect(find.textContaining('AI estimates'), findsOneWidget);
      expect(find.text('Tripod'), findsOneWidget);
      expect(find.textContaining('Not matched to a listing'), findsOneWidget);

      await tap(tester, find.text('Save as a checklist'));
      expect(find.byType(ChecklistScreen), findsOneWidget);
      expect(find.text('Lens'), findsOneWidget);
      expect(find.text('Tripod'), findsOneWidget);
    });

    testWidgets('works in Arabic and explains a failure', (tester) async {
      await open(
        tester,
        const KitPlannerScreen(initialHobbyId: 'hobby-photography'),
        language: 'ar',
      );
      ai.failWith = AiError.refused;
      await tap(tester, find.text('خطط عدتي'));
      expect(find.textContaining('مقدرش يساعد'), findsOneWidget);
      ai.failWith = null;
      await tap(tester, find.text('خطط عدتي'));
      expect(find.text('حامل'), findsOneWidget);
    });
  });

  group('the Edge Function', () {
    /// A repository whose server gives [answer] with [status].
    AiRepository server(
      int status,
      Object answer,
      List<Map<String, dynamic>> sent,
    ) {
      final client = SupabaseClient(
        'http://localhost',
        'public-key',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/functions/v1/ai');
          sent.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response.bytes(utf8.encode(jsonEncode(answer)), status,
              headers: {'content-type': 'application/json'}, request: request);
        }),
      );
      addTearDown(client.dispose);
      return SupabaseAiRepository(client);
    }

    test('gets only the id of a text, and gives back the translation',
        () async {
      final sent = <Map<String, dynamic>>[];
      final text = await server(200, {'title': 'أ', 'body': 'ب'}, sent)
          .translate(TranslatedContent.comment, 'c1', 'ar');
      expect(text.body, 'ب');
      expect(sent.single, {
        'action': 'translate',
        'content_type': 'comment',
        'content_id': 'c1',
        'language': 'ar',
      });
    });

    test('errors become reasons the screens can explain', () async {
      for (final (status, word, error) in [
        (429, 'limit', AiError.limit),
        (422, 'refused', AiError.refused),
        (404, 'not_found', AiError.notFound),
        (404, 'NOT_DEPLOYED', AiError.unavailable),
        (503, 'unavailable', AiError.unavailable),
      ]) {
        final repository = server(status, {'error': word}, []);
        await expectLater(
          repository.translate(TranslatedContent.post, 'p', 'en'),
          throwsA(isA<AiException>().having((e) => e.error, 'error', error)),
        );
      }
      // An answer in the wrong shape is a failure too, not a crash.
      await expectLater(
        server(200, ['nonsense'], [])
            .translate(TranslatedContent.post, 'p', 'en'),
        throwsA(isA<AiException>()),
      );
    });

    test('sends the answers and reads the plan', () async {
      final sent = <Map<String, dynamic>>[];
      final plan = await server(
              200,
              {
                'advice': 'Hi',
                'items': [
                  {
                    'name_en': 'Yarn',
                    'name_ar': 'خيط',
                    'note': 'Cotton',
                    'essential': true,
                    'est_price': 150,
                    'listing_ids': ['x'],
                  },
                ],
              },
              sent)
          .planKit(
              hobbyId: 'h',
              level: SkillLevel.some,
              budget: 700,
              language: 'en');
      expect(plan.items.single.item.note, 'Cotton');
      expect(plan.items.single.listingIds, ['x']);
      expect(sent.single['level'], 'some');
      expect(sent.single['budget'], 700);
    });
  });
}
