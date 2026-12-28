import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/app.dart';
import 'package:hobiverse/core/utils/responsive.dart';
import 'package:hobiverse/features/community/presentation/widgets/community_card.dart';
import 'package:hobiverse/features/marketplace/presentation/widgets/marketplace_card.dart';
import 'package:material_ui/material_ui.dart';

/// The same app on a phone, on a tablet and while the phone is turned.
void main() {
  /// Opens the app, signed in, in a window of this size.
  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: HobiverseApp()));
    await tester.pumpAndSettle();
  }

  /// How many cards of this type start at the same height as the first one.
  int inFirstRow(WidgetTester tester, Finder cards) {
    final top = tester.getTopLeft(cards.first).dy;
    return cards
        .evaluate()
        .where((card) =>
            (tester.getTopLeft(find.byWidget(card.widget)).dy - top).abs() < 1)
        .length;
  }

  test('counts the columns that fit', () {
    expect(columnsFor(328, 200, least: 2), 2);
    expect(columnsFor(700, 200, least: 2), 3);
    expect(columnsFor(1040, 200, least: 2), 5);
  });

  testWidgets('a phone has bottom tabs, a tablet has side tabs',
      (tester) async {
    await open(tester, const Size(390, 844));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grids get more columns in a wide window', (tester) async {
    await open(tester, const Size(390, 2000));
    await tester.tap(find.byIcon(Icons.groups_outlined).last);
    await tester.pumpAndSettle();
    expect(inFirstRow(tester, find.byType(CommunityCard)), 2);

    tester.view.physicalSize = const Size(1280, 2000);
    await tester.pumpAndSettle();
    expect(inFirstRow(tester, find.byType(CommunityCard)), greaterThan(3));

    await tester.tap(find.byIcon(Icons.storefront_outlined));
    await tester.pumpAndSettle();
    expect(inFirstRow(tester, find.byType(MarketplaceCard)), greaterThan(2));
  });

  testWidgets('turning the phone keeps the open tab and what was typed',
      (tester) async {
    await open(tester, const Size(390, 844));
    await tester.tap(find.byIcon(Icons.groups_outlined).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'photo');
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'photo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
