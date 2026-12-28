import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/community/presentation/screens/communities_screen.dart';
import '../../features/feed/presentation/screens/feed_screen.dart';
import '../../features/marketplace/presentation/screens/marketplace_screen.dart';
import '../../features/notifications/presentation/widgets/push_listener.dart';
import '../../features/onboarding/presentation/widgets/onboarding_gate.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import 'routes.dart';
import 'scaffold_with_nav_bar.dart';

// Owner: Member 4. Add your routes in routes.dart and register them here.
final routerProvider = Provider<GoRouter>((ref) {
  // Tells the router to check the redirect again when someone signs in or out.
  final authChanged = ValueNotifier<String?>(ref.read(authProvider));
  ref.listen(authProvider, (_, userId) => authChanged.value = userId);
  ref.onDispose(authChanged.dispose);

  return GoRouter(
    initialLocation: Routes.feed,
    refreshListenable: authChanged,
    // Signed out: always the login screen. Signed in: never the login screen.
    redirect: (context, state) {
      final signedIn = ref.read(authProvider) != null;
      final atLogin = state.matchedLocation == Routes.login;
      if (!signedIn && !atLogin) return Routes.login;
      if (signedIn && atLogin) return Routes.feed;
      return null;
    },
    // An address the app doesn't have, for example the one an expired email
    // link leaves behind, opens the feed (or the login screen).
    onException: (_, __, router) => router.go(Routes.feed),
    routes: [
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            PushListener(child: ScaffoldWithNavBar(shell: shell)),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.feed,
                builder: (_, __) => const OnboardingGate(child: FeedScreen()))
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.marketplace,
                builder: (_, __) => const MarketplaceScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.communities,
                builder: (_, __) => const CommunitiesScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.messages,
                builder: (_, __) => const ConversationsScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: Routes.profile, builder: (_, __) => const ProfileScreen())
          ]),
        ],
      ),
    ],
  );
});
