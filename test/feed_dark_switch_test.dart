import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/theme/app_colors.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/feed/presentation/widgets/community_row.dart';
import 'package:hobiverse/features/discovery/data/models/hobby.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The names under the patches follow a switch to dark mode at once.
void main() {
  testWidgets('patch names change color with the mode', (tester) async {
    final row = CommunityRow(
      title: 'Your communities',
      hobbies: [Hobby(id: '1', slug: 'art', nameEn: 'Art', nameAr: 'فن')],
      onOpen: (_) {},
    );
    Color? colorOf(String text) => tester
        .widget<RichText>(find.descendant(
            of: find.text(text), matching: find.byType(RichText)))
        .text
        .style!
        .color;
    Widget app(ThemeMode mode) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: row),
        );
    await tester.pumpWidget(app(ThemeMode.light));
    await tester.pumpAndSettle();
    expect(colorOf('Art'), AppColors.darkBrown);
    await tester.pumpWidget(app(ThemeMode.dark));
    await tester.pumpAndSettle();
    expect(colorOf('Art'), AppColors.cream);
  });
}
