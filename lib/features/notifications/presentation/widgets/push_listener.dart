// Owner: M4.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/models/app_notification.dart';
import '../providers/push_providers.dart';
import 'notification_open.dart';
import 'notification_text.dart';

/// Sits around the signed-in app: registers this phone for pushes, shows the
/// ones that arrive while the app is open, and opens the ones that are tapped.
class PushListener extends ConsumerStatefulWidget {
  /// Creates the listener around [child].
  const PushListener({super.key, required this.child});

  final Widget child;

  /// Creates the state that holds the subscriptions.
  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  final _subscriptions = <StreamSubscription<Object>>[];
  String? _language;

  /// Runs at the start and when the app's language changes, because the
  /// server writes the pushes in that language.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    final isFirst = _language == null;
    _language = language;
    if (isFirst) {
      _start();
    } else {
      _register(null);
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  // Asks for permission, registers and starts listening.
  Future<void> _start() async {
    final service = ref.read(pushServiceProvider);
    if (!service.isSupported) return;
    try {
      await service.start();
      if (!mounted) return;
      _subscriptions.add(service.received().listen(_show));
      _subscriptions.add(service.opened().listen(_open));
      _subscriptions.add(service.tokenChanges().listen(_register));
      final first = await service.openedAtStart();
      if (!mounted) return;
      if (first != null) _open(first);
      await service.isAllowed(ask: true);
      await _register(null);
    } catch (_) {
      // No Google Play services or no internet: the app works without push.
    }
  }

  // Saves this phone's token for whoever is signed in.
  Future<void> _register(String? newToken) async {
    final service = ref.read(pushServiceProvider);
    if (!service.isSupported) return;
    try {
      final repository = ref.read(pushRepositoryProvider);
      final token = newToken ?? await service.getToken();
      if (!mounted || token == null || ref.read(authProvider) == null) return;
      await repository.register(token, _language!);
    } catch (_) {
      // Tried again at the next start.
    }
  }

  // The app is open: a short message with a way to go there. New chat
  // messages already show in the open chat and on the Messages tab.
  Future<void> _show(AppNotification notification) async {
    if (!mounted || notification.type == NotificationType.message) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    var name = '';
    try {
      final actor =
          await ref.read(profileByIdProvider(notification.actorId).future);
      name = actor?.displayName ?? '';
    } catch (_) {
      // The message still makes sense without the name.
    }
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(notificationText(l10n, notification.type, name)),
      action: SnackBarAction(
        label: l10n.notificationOpen,
        onPressed: () => _open(notification),
      ),
    ));
  }

  // Opens what the push is about.
  void _open(AppNotification notification) {
    if (mounted) openNotification(context, notification);
  }

  /// Draws the app itself.
  @override
  Widget build(BuildContext context) => widget.child;
}
