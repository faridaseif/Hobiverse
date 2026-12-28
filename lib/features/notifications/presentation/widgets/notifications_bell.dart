// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/notifications_providers.dart';
import '../screens/notifications_screen.dart';

/// A bell with the number of unread notifications. Opens the list.
/// Any main screen can put it in its top row.
class NotificationsBell extends ConsumerWidget {
  /// Creates the bell.
  const NotificationsBell({super.key});

  /// Draws the bell and its badge (hidden when everything is read).
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unread = ref.watch(unreadNotificationsProvider);
    return IconButton(
      tooltip: l10n.notificationsTitle,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
      ),
    );
  }
}
