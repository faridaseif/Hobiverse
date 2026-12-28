import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/app.dart';
import 'package:hobiverse/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';
import 'package:hobiverse/features/auth/presentation/screens/login_screen.dart';
import 'package:hobiverse/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// Opens the whole app with a signed-out mock auth.
Future<ProviderContainer> _openSignedOut(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider
            .overrideWithValue(MockAuthRepository(signedInAs: null)),
      ],
      child: const HobiverseApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(HobiverseApp)));
}

void main() {
  group('MockAuthRepository', () {
    test('logs in a test user with the right password', () async {
      final auth = MockAuthRepository(signedInAs: null);
      await auth.signIn(
          email: 'Farida@hobiverse.test', password: 'password123');
      expect(auth.currentUserId, 'user-farida');
    });

    test('rejects a wrong password', () async {
      final auth = MockAuthRepository(signedInAs: null);
      expect(
        () => auth.signIn(email: 'farida@hobiverse.test', password: 'nope123'),
        throwsException,
      );
      expect(auth.currentUserId, isNull);
    });

    test('signs up, then out', () async {
      final auth = MockAuthRepository(signedInAs: null);
      final signedIn = await auth.signUp(
        email: 'laila@hobiverse.test',
        password: 'secret1',
        username: 'laila',
        fullName: 'Laila',
      );
      expect(signedIn, isTrue);
      expect(auth.currentUserId, 'user-laila');
      await auth.signOut();
      expect(auth.currentUserId, isNull);
    });
  });

  testWidgets('signed out opens the login screen', (tester) async {
    await _openSignedOut(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('the login form checks its fields', (tester) async {
    await _openSignedOut(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
  });

  testWidgets('a wrong password shows a message', (tester) async {
    await _openSignedOut(tester);
    await tester.enterText(
        find.byType(TextFormField).at(0), 'farida@hobiverse.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong12');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('logging in opens the app, logging out goes back',
      (tester) async {
    final container = await _openSignedOut(tester);
    await tester.enterText(
        find.byType(TextFormField).at(0), 'farida@hobiverse.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(container.read(authProvider), 'user-farida');
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    final logOut = find.widgetWithText(ListTile, 'Log out');
    await tester.scrollUntilVisible(
      logOut,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(logOut);
    await tester.pumpAndSettle();
    await tester.tap(logOut);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(container.read(authProvider), isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('signing up opens the app', (tester) async {
    final container = await _openSignedOut(tester);
    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Laila Hassan');
    await tester.enterText(fields.at(1), 'laila');
    await tester.enterText(fields.at(2), 'laila@hobiverse.test');
    await tester.enterText(fields.at(3), 'secret1');
    await tester.enterText(fields.at(4), 'secret2');
    final button = find.widgetWithText(ElevatedButton, 'Create account');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text("The passwords don't match"), findsOneWidget);

    await tester.enterText(fields.at(4), 'secret1');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(container.read(authProvider), 'user-laila');
    expect(find.byType(SignUpScreen), findsNothing);
    await tester.tap(find.text('Skip')); // the hobby picker, for a new account
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('the login screen fits a small phone in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: appDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
