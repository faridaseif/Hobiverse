import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/core/widgets/hobby_patch.dart';
import 'package:hobiverse/core/widgets/post_card.dart';
import 'package:hobiverse/core/widgets/price_tag.dart';
import 'package:hobiverse/core/widgets/ticket.dart';
import 'package:hobiverse/features/feed/presentation/screens/feed_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The redesigned feed fits small phones in every language, theme and text
/// size. An overflow anywhere makes these tests fail.
void main() {
  // Shows the whole feed on a narrow, very tall screen.
  Future<void> showFeed(
    WidgetTester tester, {
    required String language,
    required ThemeData theme,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(320, 4200);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: theme,
        locale: Locale(language),
        localizationsDelegates: appDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FeedScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final language in ['en', 'ar']) {
    testWidgets('fits a small phone in light and dark ($language)',
        (tester) async {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await showFeed(tester, language: language, theme: theme);
        expect(find.byType(HobbyPatch), findsWidgets);
        expect(find.byType(Ticket), findsWidgets);
        expect(find.byType(PriceTag), findsWidgets);
        expect(find.byType(PostCard), findsNWidgets(5));
      }
    });

    testWidgets('fits with large text ($language)', (tester) async {
      await showFeed(
        tester,
        language: language,
        theme: AppTheme.light,
        textScale: 1.6,
      );
      expect(find.byType(PostCard), findsNWidgets(5));
    });
  }

  testWidgets('liking a post from the feed changes its count', (tester) async {
    await showFeed(tester, language: 'en', theme: AppTheme.light);
    final post = find.widgetWithText(
      PostCard,
      'Acrylic or gouache for beginners?',
    );
    final before = tester.widget<PostCard>(post).likeCount;
    await tester
        .tap(find.descendant(of: post, matching: find.byTooltip('Like')));
    await tester.pumpAndSettle();
    expect(tester.widget<PostCard>(post).likeCount, before + 1);
    expect(
      find.descendant(of: post, matching: find.byTooltip('Unlike')),
      findsOneWidget,
    );
  });
}
