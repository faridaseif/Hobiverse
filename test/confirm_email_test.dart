// The confirmation screens and messages, in the whole app with fake sign-in.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hobiverse/app.dart';
import 'package:hobiverse/core/config/app_preferences.dart';
import 'package:hobiverse/core/router/app_router.dart';
import 'package:hobiverse/core/widgets/session_scope.dart';
import 'package:hobiverse/features/auth/data/repositories/auth_repository.dart';
import 'package:hobiverse/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';
import 'package:hobiverse/features/auth/presentation/screens/confirm_email_screen.dart';
import 'package:hobiverse/features/auth/presentation/screens/login_screen.dart';
import 'package:hobiverse/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens the app with [auth] in a [size] window, in [locale].
Future<void> _open(
  WidgetTester tester,
  MockAuthRepository auth, {
  Size size = const Size(360, 720),
  String locale = 'en',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.localesTestValue = [Locale(locale)];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  SharedPreferences.setMockInitialValues({'language': locale});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    SessionScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        preferencesProvider.overrideWithValue(preferences),
      ],
      child: const HobiverseApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Fills the login form and sends it.
Future<void> _logIn(WidgetTester tester, String email) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(
      find.byType(TextFormField).at(1), MockAuthRepository.testPassword);
  final button = find.widgetWithText(ElevatedButton, 'Log in');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sign up, confirm, log in, pick hobbies', (tester) async {
    final auth = MockAuthRepository(signedInAs: null, mustConfirm: true);
    await _open(tester, auth);
    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    const email = 'mona@hobiverse.test';
    const password = MockAuthRepository.testPassword;
    const answers = ['Mona Adel', 'mona', email, password, password];
    for (var i = 0; i < answers.length; i++) {
      await tester.enterText(fields.at(i), answers[i]);
    }
    final create = find.widgetWithText(ElevatedButton, 'Create account');
    await tester.ensureVisible(create);
    await tester.tap(create);
    await tester.pumpAndSettle();

    // The link is on its way; another one can be sent after a minute.
    expect(find.byType(ConfirmEmailScreen), findsOneWidget);
    expect(find.text(email), findsOneWidget);
    expect(find.text('Send a new link'), findsNothing);
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    final resend = find.widgetWithText(ElevatedButton, 'Send a new link');
    await tester.ensureVisible(resend);
    await tester.tap(resend);
    await tester.pumpAndSettle();
    expect(auth.resent, [email]);
    await tester.pump(const Duration(seconds: 5)); // the message goes away
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Back to log in'));
    await tester.tap(find.text('Back to log in'));
    await tester.pumpAndSettle();

    // Logging in too early explains and offers the link again.
    await _logIn(tester, email);
    expect(find.byType(ConfirmEmailScreen), findsOneWidget);
    expect(find.text(email), findsWidgets);
    await tester.pump(const Duration(seconds: 5)); // the message goes away
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Back to log in'));
    await tester.tap(find.text('Back to log in'));
    await tester.pumpAndSettle();

    // After confirming, the hobby picker opens once, over the feed.
    auth.unconfirmed.clear();
    await _logIn(tester, email);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await _logIn(tester, email);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('an old link explains and offers a new one', (tester) async {
    await _open(
      tester,
      MockAuthRepository(signedInAs: null, notice: AuthNotice.linkExpired),
    );
    expect(find.textContaining('expired or was already used'), findsOneWidget);
    await tester.tap(find.text('Send a new link'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmEmailScreen), findsOneWidget);
    final send = find.widgetWithText(ElevatedButton, 'Send a new link');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('an ended session closes every screen and says why',
      (tester) async {
    final auth = MockAuthRepository();
    await _open(tester, auth);
    final context = tester.element(find.byType(NavigationBar));
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('secret'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('secret'), findsOneWidget);
    auth.testExpire();
    await tester.pumpAndSettle();
    expect(find.text('secret'), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('Your session has ended'), findsOneWidget);
  });

  testWidgets('every address needs a login, and unknown ones open the feed',
      (tester) async {
    final auth = MockAuthRepository(signedInAs: null);
    await _open(tester, auth);
    GoRouter router() => ProviderScope.containerOf(
          tester.element(find.byType(HobiverseApp)),
        ).read(routerProvider);
    const old = '/error=access_denied&error_code=otp_expired&sb=';
    for (final path in ['/profile', '/messages', '/communities', old]) {
      router().go(path);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget, reason: path);
    }
    await _logIn(tester, 'farida@hobiverse.test');
    router().go(old);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.textContaining('Page Not Found'), findsNothing);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('the new screens fit a small phone in $locale', (tester) async {
      await _open(
        tester,
        MockAuthRepository(signedInAs: null, notice: AuthNotice.linkExpired),
        size: const Size(320, 568),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      final newLink = find.descendant(
        of: find.byType(Card),
        matching: find.byType(TextButton),
      );
      await tester.ensureVisible(newLink);
      await tester.tap(newLink);
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmEmailScreen), findsOneWidget);
      final title = locale == 'ar' ? 'شوف إيميلك' : 'Check your email';
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
