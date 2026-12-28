import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/features/location/data/services/governorate_centers.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_repository.dart';
import 'package:hobiverse/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:hobiverse/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:hobiverse/features/profile/presentation/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'listing_details_test.dart' show pumpApp;

void main() {
  test('the mock refuses a username someone else has', () async {
    final profiles = MockProfileRepository();
    final farida = (await profiles.getProfile('user-farida'))!;
    expect(
      () => profiles.updateProfile(farida.copyWith(username: 'salma')),
      throwsException,
    );
  });

  testWidgets('shows Farida, her governorate, stats and the menu',
      (tester) async {
    await pumpApp(tester, MockMarketplaceRepository(), const ProfileScreen());
    expect(find.text('Farida Seif'), findsOneWidget);
    expect(find.text('@farida'), findsOneWidget);
    expect(find.text('Cairo'), findsOneWidget);
    expect(find.text('Listings'), findsOneWidget);
    expect(find.text('Member since'), findsOneWidget);
    expect(find.text('My listings'), findsOneWidget);
    expect(find.text('My purchases'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing saves and shows the new name', (tester) async {
    await pumpApp(tester, MockMarketplaceRepository(), const ProfileScreen());
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Farida S.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'About you'),
      'Now into resin art.',
    );
    final save = find.text('Save changes');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('Profile saved'), findsOneWidget);
    expect(find.text('Farida S.'), findsOneWidget);
    expect(find.text('Now into resin art.'), findsOneWidget);
  });

  testWidgets('a taken username shows a message and stays', (tester) async {
    await pumpApp(tester, MockMarketplaceRepository(), const ProfileScreen());
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'salma',
    );
    final save = find.text('Save changes');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('This username is taken'), findsOneWidget);
    expect(find.byType(EditProfileScreen), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('profile and edit fit a small phone in $locale',
        (tester) async {
      await pumpApp(
        tester,
        MockMarketplaceRepository(),
        const ProfileScreen(),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Use my location picks the governorate', (tester) async {
    await pumpApp(tester, MockMarketplaceRepository(), const ProfileScreen());
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester
        .tap(find.widgetWithText(DropdownButtonFormField<int>, 'Cairo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giza').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();
    expect(find.text('Found you in Cairo'), findsOneWidget);
    expect(
      find.widgetWithText(DropdownButtonFormField<int>, 'Cairo'),
      findsOneWidget,
    );
  });

  test('the nearest governorate to a point', () {
    expect(nearestGovernorateId(31.21, 29.95), 3); // Alexandria
    expect(nearestGovernorateId(25.70, 32.63), 26); // Luxor
  });
}
