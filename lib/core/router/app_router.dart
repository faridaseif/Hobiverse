import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/community/presentation/screens/communities_screen.dart';
import '../../features/feed/presentation/screens/feed_screen.dart';
import '../../features/marketplace/presentation/screens/marketplace_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import 'routes.dart';
import 'scaffold_with_nav_bar.dart';

// Owner: Member 4. Add your routes in routes.dart and register them here.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.feed,
    // TODO(M4): redirect to Routes.login when there is no Supabase session.
    routes: [
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ScaffoldWithNavBar(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.feed, builder: (_, __) => const FeedScreen())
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
