import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/community/presentation/providers/community_session_provider.dart';
import 'package:hobiverse/features/community/presentation/screens/community_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/create_post_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/community/presentation/widgets/comment_tile.dart';
import 'package:hobiverse/features/community/presentation/widgets/post_tile.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// Returns a sample photo instead of opening the gallery.
class FakePicker extends PhotoPicker {
  @override
  Future<List<String>> pick(ImageSource source, int room) async =>
      ['assets/images/hobbies/crochet.jpg'];
}

/// The app showing [home], signed in as [user].
Widget app(
  Widget home, {
  String user = mockFarida,
  Locale? locale,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return ProviderScope(
    overrides: [
      communityCurrentUserProvider.overrideWithValue(user),
      photoPickerProvider.overrideWithValue(FakePicker()),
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

/// The actions menu in the app bar (the post's own menu).
Finder get appBarMenu => find.descendant(
      of: find.byType(AppBar),
      matching: find.byTooltip('More actions'),
    );

/// The actions menu of the comment that shows [text].
Finder commentMenu(String text) => find.descendant(
      of: find.ancestor(
          of: find.text(text), matching: find.byType(CommentTile)),
      matching: find.byTooltip('More actions'),
    );

void main() {
  testWidgets('write a showcase post with a photo', (tester) async {
    await tester.pumpWidget(app(const CommunityScreen(hobbyId: 'hobby-lego')));
    await tester.pumpAndSettle();
    expect(find.byType(PostTile), findsOneWidget);

    await tester.tap(find.text('New post'));
    await tester.pumpAndSettle();

    // An empty post is refused.
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Write something first.'), findsOneWidget);

    await tester.tap(find.text('Discussion'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Showcase').last);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextFormField).at(1), 'My first LEGO city block');
    await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove photo'), findsOneWidget);

    await tester.ensureVisible(find.text('Post'));
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Your post is live.'), findsOneWidget);
    expect(find.byType(PostTile), findsWidgets);
    expect(find.text('My first LEGO city block'), findsOneWidget);
    expect(find.text('3 posts'), findsOneWidget);
  });

  testWidgets('the Questions tab starts a question', (tester) async {
    await tester.pumpWidget(app(const CommunityScreen(hobbyId: 'hobby-art')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New post'));
    await tester.pumpAndSettle();
    expect(find.byType(CreatePostScreen), findsOneWidget);
    expect(find.text('Question'), findsOneWidget);
  });

  testWidgets('a question written from Posts opens the Questions tab',
      (tester) async {
    await tester.pumpWidget(app(const CommunityScreen(hobbyId: 'hobby-art')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New post'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discussion'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Question').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Which brush?');
    await tester.enterText(find.byType(TextFormField).at(1), 'For ink');
    await tester.ensureVisible(find.text('Post'));
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Which brush?'), findsOneWidget);
  });

  testWidgets('like and unlike from the list', (tester) async {
    await tester
        .pumpWidget(app(const CommunityScreen(hobbyId: 'hobby-gaming')));
    await tester.pumpAndSettle();
    expect(find.text('0 likes'), findsOneWidget);
    await tester.tap(find.text('0 likes'));
    await tester.pumpAndSettle();
    expect(find.text('1 like'), findsOneWidget);
    await tester.tap(find.text('1 like'));
    await tester.pumpAndSettle();
    expect(find.text('0 likes'), findsOneWidget);
  });

  testWidgets('comment, reply, edit and delete your own', (tester) async {
    // post-4 is Youssef's discussion with one comment by Omar.
    await tester.pumpWidget(app(const PostDetailsScreen(postId: 'post-4')));
    await tester.pumpAndSettle();
    // Not my post: the menu only offers Report.
    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    await tester.tapAt(Offset.zero); // close the menu
    await tester.pumpAndSettle();
    expect(find.byType(CommentTile), findsOneWidget);

    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.text('Replying to Omar Khaled'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Me too!');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Me too!'), findsOneWidget);
    expect(find.text('Replying to Omar Khaled'), findsNothing);
    expect(find.text('2 comments'), findsOneWidget);
    // A reply has no Reply button of its own.
    expect(find.text('Reply'), findsOneWidget);

    // My own comment has Edit and Delete.
    await tester.tap(commentMenu('Me too!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Count me in too!');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Count me in too!'), findsOneWidget);

    await tester.tap(commentMenu('Count me in too!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Comment deleted.'), findsOneWidget);
    expect(find.byType(CommentTile), findsOneWidget);
  });

  testWidgets('the question author picks the best answer', (tester) async {
    // post-2 is Omar's question; comment-5 (Mariam) is the best answer.
    await tester.pumpWidget(
      app(const PostDetailsScreen(postId: 'post-2'), user: mockOmar),
    );
    await tester.pumpAndSettle();
    expect(find.text('Answers'), findsOneWidget);
    expect(find.text('Best answer'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('A used 50 mm f/1.8 is perfect for street.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Farida's answer is the first non-best one: make it the best.
    final faridaTile = find.ancestor(
      of: find.text('A used 50 mm f/1.8 is perfect for street.'),
      matching: find.byType(CommentTile),
    );
    await tester.tap(
      find.descendant(of: faridaTile, matching: find.byTooltip('More actions')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as best answer'));
    await tester.pumpAndSettle();

    expect(find.text('Best answer'), findsOneWidget);
    final best = tester.widget<CommentTile>(find.byType(CommentTile).first);
    expect(best.comment.id, 'comment-3');
  });

  testWidgets('others cannot pick a best answer', (tester) async {
    await tester.pumpWidget(app(const PostDetailsScreen(postId: 'post-2')));
    await tester.pumpAndSettle();
    const mine = 'A used 50 mm f/1.8 is perfect for street.';
    await tester.scrollUntilVisible(
      find.text(mine),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Farida's own answer has Edit, but no best-answer items.
    await tester.tap(commentMenu(mine));
    await tester.pumpAndSettle();
    expect(find.text('Mark as best answer'), findsNothing);
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('the author edits and deletes the post', (tester) async {
    await tester.pumpWidget(
      app(const CommunityScreen(hobbyId: 'hobby-lego'), user: mockSalma),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PostTile));
    await tester.pumpAndSettle();

    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text("Photos can't be changed after posting."), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), 'Edited text');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Post updated.'), findsOneWidget);
    expect(find.text('Edited text'), findsOneWidget);

    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Post deleted.'), findsOneWidget);
    expect(find.byType(PostDetailsScreen), findsNothing);
    expect(find.text('No posts yet. Be the first to share!'), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('post pages fit a small dark phone in $locale', (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app(
        const PostDetailsScreen(postId: 'post-1'),
        locale: Locale(locale),
        themeMode: ThemeMode.dark,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton).last); // Reply
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(app(
        const CreatePostScreen(hobbyId: 'hobby-art'),
        locale: Locale(locale),
        themeMode: ThemeMode.dark,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
