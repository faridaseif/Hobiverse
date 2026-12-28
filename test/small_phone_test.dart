import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/core/utils/text_direction.dart';
import 'package:hobiverse/core/widgets/app_button.dart';
import 'package:hobiverse/features/ai/data/repositories/mock_ai_repository.dart';
import 'package:hobiverse/features/ai/presentation/providers/ai_providers.dart';
import 'package:hobiverse/features/discovery/presentation/screens/hobby_finder_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/kit_planner_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/starter_kit_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Problems first seen on a real Galaxy J5 Prime (360 x 640).
void main() {
  // Shows [screen] on that phone, presses its button and returns how far down
  // the button is afterwards.
  Future<double> press(WidgetTester tester, Widget screen, String chip) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [aiRepositoryProvider.overrideWithValue(MockAiRepository())],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: screen,
      ),
    ));
    await tester.pumpAndSettle();
    if (chip.isNotEmpty) await tester.tap(find.text(chip));
    final button = find.widgetWithIcon(AppButton, Icons.auto_awesome);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    // A long list lets go of a button that is far above the screen.
    if (button.evaluate().isEmpty) return 0;
    return tester.getBottomLeft(button).dy;
  }

  // The button has moved up under the top bar, so the answer fills the screen.
  for (final (name, screen, chip) in [
    (
      'planner',
      const KitPlannerScreen(initialHobbyId: 'hobby-photography'),
      ''
    ),
    ('finder', const HobbyFinderScreen(), 'Slowing down'),
    ('kit', const StarterKitScreen(initialHobbyId: 'hobby-photography'), ''),
  ]) {
    testWidgets('$name: the answer comes into view', (tester) async {
      expect(await press(tester, screen, chip), lessThan(kToolbarHeight + 1));
    });
  }

  test('a text reads in the direction of its own language', () {
    expect(directionOf('A 4 mm hook.'), TextDirection.ltr);
    expect(directionOf('إبرة 4 mm.'), TextDirection.rtl);
  });
}
