import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/core/widgets/app_button.dart';
import 'package:hobiverse/core/widgets/error_state.dart';
import 'package:hobiverse/features/checklists/data/models/checklist.dart';
import 'package:hobiverse/features/checklists/data/models/checklist_item.dart';
import 'package:hobiverse/features/checklists/data/repositories/mock_checklists_repository.dart';
import 'package:hobiverse/features/checklists/presentation/providers/checklists_provider.dart';
import 'package:hobiverse/features/checklists/presentation/screens/checklist_screen.dart';
import 'package:hobiverse/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/create_post_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/starter_kit_screen.dart';
import 'package:hobiverse/features/drafts/data/models/draft.dart';
import 'package:hobiverse/features/drafts/data/repositories/mock_drafts_repository.dart';
import 'package:hobiverse/features/drafts/presentation/providers/drafts_provider.dart';
import 'package:hobiverse/features/drafts/presentation/screens/drafts_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/create_event_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/create_listing_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Refuses to save, like a full disk.
class FullDraftsRepository extends MockDraftsRepository {
  @override
  Future<int> saveDraft(Draft draft) async => throw Exception('disk full');
}

/// Cannot be read the first time.
class BrokenOnceRepository extends MockChecklistsRepository {
  bool broken = true;

  @override
  Future<List<Checklist>> getChecklists() async {
    if (broken) throw Exception('cannot open the file');
    return super.getChecklists();
  }
}

/// Shows [screen] on a small phone, on top of a blank page.
Future<void> open(
  WidgetTester tester,
  Widget screen, {
  required MockDraftsRepository drafts,
  MockChecklistsRepository? lists,
  String locale = 'en',
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(360, 760);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      draftsRepositoryProvider.overrideWithValue(drafts),
      checklistsRepositoryProvider
          .overrideWithValue(lists ?? MockChecklistsRepository()),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      locale: Locale(locale),
      localizationsDelegates: appDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Text('home')),
    ),
  ));
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(MaterialPageRoute(builder: (_) => screen));
  await tester.pumpAndSettle();
}

/// Presses the back button of the phone.
Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  const newPost = CreatePostScreen(hobbyId: 'hobby-photography');

  testWidgets('leaving a post asks; the draft is resumed, then published',
      (tester) async {
    final drafts = MockDraftsRepository();
    await open(tester, newPost, drafts: drafts);
    await tester.enterText(find.byType(TextFormField).at(0), 'My lens');
    await back(tester);
    expect(find.text('Save as a draft?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(CreatePostScreen), findsOneWidget);

    await back(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Save draft').last);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect((await drafts.getDrafts()).single.title, 'My lens');

    await open(tester, const DraftsScreen(), drafts: drafts);
    await tester.tap(find.text('My lens'));
    await tester.pumpAndSettle();
    expect(find.byType(CreatePostScreen), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), 'Which one?');
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(await drafts.getDrafts(), hasLength(1)); // changed, not copied
    // Wait until the message no longer covers the button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final publish = find.widgetWithText(AppButton, 'Post');
    await tester.scrollUntilVisible(publish, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(publish);
    await tester.pumpAndSettle();
    await tester.tap(publish);
    await tester.pumpAndSettle();
    expect(await drafts.getDrafts(), isEmpty);
    expect(find.byType(DraftsScreen), findsOneWidget);
  });

  testWidgets('an untouched form closes without a question', (tester) async {
    await open(tester, newPost, drafts: MockDraftsRepository());
    await back(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('discard leaves nothing behind', (tester) async {
    final drafts = MockDraftsRepository();
    await open(tester, newPost, drafts: drafts);
    await tester.enterText(find.byType(TextFormField).at(1), 'Never mind');
    await back(tester);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(await drafts.getDrafts(), isEmpty);
  });

  testWidgets('a draft that cannot be saved keeps the form open',
      (tester) async {
    await open(tester, newPost, drafts: FullDraftsRepository());
    await tester.enterText(find.byType(TextFormField).at(1), 'Important');
    await back(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Save draft').last);
    await tester.pumpAndSettle();
    expect(find.text('Important'), findsOneWidget);
    expect(find.text('The draft could not be saved.'), findsOneWidget);
  });

  testWidgets('an event draft brings back every field', (tester) async {
    final data = {
      'type': 'meetup',
      'hobby_id': 'hobby-photography',
      'title': 'Photo walk',
      'description': 'Bring water',
      'governorate_id': 2,
      'venue': 'Pyramids gate',
      'lat': 29.9773,
      'lng': 31.1325,
      'date': '2030-05-01T00:00:00.000',
      'start': 16 * 60 + 30,
      'end': null,
      'capacity': '12',
      'price': '50',
    };
    final drafts = MockDraftsRepository();
    final id = await drafts.saveDraft(Draft(
      kind: DraftKind.event,
      title: 'Photo walk',
      data: data,
      updatedAt: DateTime(2026),
    ));
    await open(tester, const DraftsScreen(), drafts: drafts);
    await tester.tap(find.text('Photo walk'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateEventScreen), findsOneWidget);
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect((await drafts.getDraft(id))!.data, data);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final publish = find.widgetWithText(AppButton, 'Publish event');
    await tester.scrollUntilVisible(publish, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(publish);
    await tester.pumpAndSettle();
    await tester.tap(publish);
    await tester.pumpAndSettle();
    expect(await drafts.getDrafts(), isEmpty); // published, so it is gone
  });

  testWidgets('a listing draft brings back every field', (tester) async {
    final data = {
      'type': 'swap',
      'hobby_id': 'hobby-photography',
      'condition': 'good',
      'governorate_id': 3,
      'title': 'Old camera',
      'price': '',
      'swap_for': 'A tripod',
      'description': 'Works',
    };
    final drafts = MockDraftsRepository();
    final id = await drafts.saveDraft(Draft(
      kind: DraftKind.listing,
      title: 'Old camera',
      data: data,
      photos: ['fake/photo.jpg'],
      updatedAt: DateTime(2026),
    ));
    await open(tester, const DraftsScreen(), drafts: drafts);
    await tester.tap(find.text('Old camera'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateListingScreen), findsOneWidget);
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    final saved = (await drafts.getDraft(id))!;
    expect(saved.data, data);
    expect(saved.photos, ['fake/photo.jpg']);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final publish = find.widgetWithText(AppButton, 'Publish listing');
    await tester.tap(publish);
    await tester.pumpAndSettle();
    expect(await drafts.getDrafts(), isEmpty); // published, so it is gone
  });

  testWidgets('a draft is deleted by swiping, after a question',
      (tester) async {
    final drafts = MockDraftsRepository();
    await drafts.saveDraft(Draft(
      kind: DraftKind.post,
      title: 'Old',
      data: {},
      updatedAt: DateTime(2026),
    ));
    await open(tester, const DraftsScreen(), drafts: drafts);
    await tester.drag(find.text('Old'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await drafts.getDrafts(), isEmpty);
    expect(find.textContaining('No drafts yet'), findsOneWidget);
  });

  testWidgets('a checklist: make, add, check off, edit, delete',
      (tester) async {
    final lists = MockChecklistsRepository();
    await open(tester, const ChecklistsScreen(),
        drafts: MockDraftsRepository(), lists: lists);
    await tester.tap(find.text('New checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text("This can't be empty"), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Watercolour');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Brushes');
    await tester.enterText(find.byType(TextFormField).at(1), '120');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 done'), findsOneWidget);
    expect(find.textContaining('about EGP 120 (estimate)'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 done'), findsOneWidget);

    await tester.tap(find.text('Brushes'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Soft brushes');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final item = (await lists.getChecklists()).single.items.single;
    expect(item.name, 'Soft brushes');
    expect(item.done, isTrue); // editing keeps the tick

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect((await lists.getChecklists()).single.items, isEmpty);
  });

  testWidgets('a database that cannot be read shows an error, not a spinner',
      (tester) async {
    final lists = BrokenOnceRepository();
    await open(tester, const ChecklistsScreen(),
        drafts: MockDraftsRepository(), lists: lists);
    expect(find.byType(ErrorState), findsOneWidget);
    lists.broken = false;
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('No checklists yet'), findsOneWidget);
  });

  testWidgets('a starter kit becomes a checklist with its listings',
      (tester) async {
    final lists = MockChecklistsRepository();
    await open(
        tester, const StarterKitScreen(initialHobbyId: 'hobby-photography'),
        drafts: MockDraftsRepository(), lists: lists);
    await tester.enterText(find.byType(TextFormField), '15000');
    await tester.tap(find.text('Build my kit'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Save as a checklist'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Save as a checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save as a checklist'));
    await tester.pumpAndSettle();
    expect(find.byType(ChecklistScreen), findsOneWidget);
    final list = (await lists.getChecklists()).single;
    expect(list.title, 'Photography starter kit');
    expect(list.items, isNotEmpty);
    expect(list.items.where((i) => i.listingId != null), isNotEmpty);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('a long checklist fits a phone in $locale, dark',
        (tester) async {
      final lists = MockChecklistsRepository();
      await open(tester, const ChecklistsScreen(),
          drafts: MockDraftsRepository(),
          lists: lists,
          locale: locale,
          theme: AppTheme.dark);
      final container = ProviderScope.containerOf(
          tester.element(find.byType(ChecklistsScreen)));
      await container.read(checklistsProvider.notifier).create(
        'A very long title for a list ' * 2,
        items: [
          for (var i = 0; i < 12; i++)
            ChecklistItem(
                name: 'A long material name that needs two lines $i',
                estPrice: 12000,
                listingId: 'x'),
        ],
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.byType(ChecklistScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
