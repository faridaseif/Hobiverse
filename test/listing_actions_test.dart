import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/app.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/marketplace/presentation/providers/mock_user_provider.dart';
import 'package:material_ui/material_ui.dart';

// Farida's listing. Her own listings are hidden from browse, so browse is
// opened as Omar and My listings as Farida.
const _title = 'Stand mixer, 5 litre bowl';

/// The whole app (router, tabs and theme) on the Marketplace tab.
Future<void> _openMarketplace(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: HobiverseApp()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Marketplace').last);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The back, share and heart buttons can be seen and tapped.
void _expectTopButtons() {
  expect(find.byIcon(Icons.arrow_back).hitTestable(), findsOneWidget);
  expect(find.byIcon(Icons.share_outlined).hitTestable(), findsOneWidget);
  expect(find.byTooltip('Save item').hitTestable(), findsWidgets);
}

void main() {
  testWidgets('from browse: top buttons and the buyer bar', (tester) async {
    await _openMarketplace(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HobiverseApp)),
    );
    container.read(mockUserProvider.notifier).select(mockOmar);
    await tester.pumpAndSettle();

    await _tap(tester, find.text(_title).first);
    _expectTopButtons();
    expect(find.text('Message').hitTestable(), findsOneWidget);
    expect(find.text('Request to buy').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('from My listings: top buttons and the owner bar',
      (tester) async {
    await _openMarketplace(tester);
    await _tap(tester, find.byIcon(Icons.more_vert));
    await _tap(tester, find.text('My listings'));

    await _tap(tester, find.text(_title));
    _expectTopButtons();
    expect(find.text('Edit').hitTestable(), findsOneWidget);
    expect(find.text('Mark as sold').hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline).hitTestable(), findsOneWidget);
    // The visible name is "You", the initial is still Farida's.
    expect(find.widgetWithText(CircleAvatar, 'F'), findsOneWidget);
    expect(find.widgetWithText(CircleAvatar, 'Y'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
