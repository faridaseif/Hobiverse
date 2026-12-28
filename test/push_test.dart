import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/notifications/data/models/app_notification.dart';
import 'package:hobiverse/features/notifications/data/repositories/mock_push_repository.dart';
import 'package:hobiverse/features/notifications/data/services/mock_push_service.dart';
import 'package:hobiverse/features/notifications/presentation/providers/push_providers.dart';
import 'package:hobiverse/features/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:hobiverse/features/notifications/presentation/widgets/push_listener.dart';
import 'package:material_ui/material_ui.dart';

/// Push notifications: registering, showing, opening, settings and sign-out.
void main() {
  late MockPushService phone;
  late MockPushRepository server;
  setUp(() {
    phone = MockPushService(isSupported: true);
    server = MockPushRepository();
  });

  /// A push as Firebase delivers it.
  AppNotification push(String type, String entity) => AppNotification.fromPush({
        'id': 'n1',
        'type': type,
        'actor_id': 'user-salma',
        'entity_id': entity,
      })!;

  /// Shows [child] and gives back the app's state.
  Future<ProviderContainer> open(
    WidgetTester tester,
    Widget child, {
    String language = 'en',
  }) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        pushServiceProvider.overrideWithValue(phone),
        pushRepositoryProvider.overrideWithValue(server),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: Locale(language),
        localizationsDelegates: appDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: child,
      ),
    ));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  const home = PushListener(child: Scaffold(body: Text('home')));

  test('reads our pushes and ignores everything else', () {
    expect(push('swap_offer', 'o').type, NotificationType.swapOffer);
    expect(push('event_reminder', 'e').type, NotificationType.eventReminder);
    expect(push('follow', '').entityId, isNull);
    expect(AppNotification.fromPush({}), isNull);
    expect(
      AppNotification.fromPush({'id': 'x', 'type': 'new', 'actor_id': 'a'}),
      isNull,
    );
    // A row from a newer version is left out of the list, not a crash.
    expect(AppNotification.isKnown({'type': 'something_new'}), isFalse);
    expect(AppNotification.isKnown({'type': 'event_reminder'}), isTrue);
  });

  testWidgets('registers this phone, and again with a new token',
      (tester) async {
    await open(tester, home, language: 'ar');
    expect(server.tokens, {'phone-1': 'ar'});
    phone.tokens.add('phone-2');
    await tester.pumpAndSettle();
    expect(server.tokens['phone-2'], 'ar');
  });

  testWidgets('does nothing where push is not supported', (tester) async {
    phone = MockPushService();
    await open(tester, home);
    expect(server.tokens, isEmpty);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('shows a push while the app is open and opens it',
      (tester) async {
    await open(tester, home);
    phone.incoming.add(push('like', 'post-1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('liked your post'), findsOneWidget);
    expect(find.textContaining('Salma'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);
  });

  testWidgets('stays quiet about chat messages while the app is open',
      (tester) async {
    await open(tester, home);
    phone.incoming.add(push('message', 'chat-1'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a tap in the background opens the event', (tester) async {
    await open(tester, home);
    phone.taps.add(push('event_reminder', 'event-1'));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
  });

  testWidgets('a tap that starts the app opens the event', (tester) async {
    phone.startedBy = push('rsvp', 'event-1');
    await open(tester, home);
    expect(find.byType(EventDetailsScreen), findsOneWidget);
  });

  testWidgets('signing out removes the token first', (tester) async {
    final app = await open(tester, home);
    expect(server.tokens, isNotEmpty);
    await app.read(authProvider.notifier).signOut();
    expect(server.tokens, isEmpty);
    expect(phone.token, isNull);
    expect(app.read(authProvider), isNull);
  });

  testWidgets('signing out works without internet', (tester) async {
    final app = await open(tester, home);
    server.fails = true;
    await app.read(authProvider.notifier).signOut();
    expect(phone.token, isNull); // the old token no longer reaches this phone
    expect(app.read(authProvider), isNull);
  });

  testWidgets('the settings save, and go back when saving fails',
      (tester) async {
    await open(tester, const NotificationSettingsScreen());
    final likes =
        find.widgetWithText(SwitchListTile, 'Comments, likes and followers');
    await tester.tap(likes);
    await tester.pumpAndSettle();
    expect(server.settings.community, isFalse);
    expect(server.settings.messages, isTrue);

    server.fails = true;
    await tester.tap(likes);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(likes).value, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('the settings say when the phone blocks notifications',
      (tester) async {
    phone.allowed = false;
    await open(tester, const NotificationSettingsScreen(), language: 'ar');
    expect(find.textContaining('مقفولة'), findsOneWidget);
  });
}
