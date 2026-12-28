import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_delegates.dart';
import 'core/config/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'core/widgets/phone_frame.dart';
import 'core/widgets/session_scope.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

/// Lets main() show a message before any screen is known.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// The root widget: themes, languages and the router.
class HobiverseApp extends ConsumerWidget {
  const HobiverseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Signing out, or an expired session, clears everything on screen.
    ref.listen(authProvider, (before, now) {
      if (before != null && before != now) SessionScope.restart(context);
    });
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Hobiverse',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      routerConfig: router,
      // Lets a mouse drag lists too, so pull-to-refresh works in Chrome.
      scrollBehavior: const MaterialScrollBehavior()
          .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: appDelegates,
      builder: (context, child) => PhoneFrame(child: child!),
    );
  }
}
