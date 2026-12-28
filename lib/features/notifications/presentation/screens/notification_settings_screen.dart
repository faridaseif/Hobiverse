// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_width.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/notification_settings.dart';
import '../providers/push_providers.dart';

/// Which notifications the phone shows, as four switches.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const NotificationSettingsScreen({super.key});

  /// Creates the state that knows if Android blocks the notifications.
  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _isBlocked = false;

  @override
  void initState() {
    super.initState();
    _checkPhone();
  }

  // Finds out if the notifications are off in the phone's own settings.
  Future<void> _checkPhone() async {
    final service = ref.read(pushServiceProvider);
    if (!service.isSupported) return;
    try {
      await service.start();
      final allowed = await service.isAllowed();
      if (mounted) setState(() => _isBlocked = !allowed);
    } catch (_) {
      // The switches still work.
    }
  }

  // Saves a switch, showing a message when that fails.
  Future<void> _save(NotificationSettings settings) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.somethingWentWrong;
    try {
      await ref.read(notificationSettingsProvider.notifier).save(settings);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // The explanation and the switches.
  Widget _buildSwitches(AppLocalizations l10n, NotificationSettings settings) {
    final text = Theme.of(context).textTheme;
    final isSupported = ref.watch(pushServiceProvider).isSupported;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(l10n.notifSettingsIntro, style: text.bodyLarge),
        if (!isSupported || _isBlocked) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            isSupported
                ? l10n.notifSettingsBlocked
                : l10n.notifSettingsOnlyPhone,
            style: text.bodyMedium,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SwitchListTile(
                title: Text(l10n.notifSettingsMessages),
                value: settings.messages,
                onChanged: (on) => _save(settings.copyWith(messages: on)),
              ),
              SwitchListTile(
                title: Text(l10n.notifSettingsOffers),
                value: settings.offers,
                onChanged: (on) => _save(settings.copyWith(offers: on)),
              ),
              SwitchListTile(
                title: Text(l10n.notifSettingsCommunity),
                value: settings.community,
                onChanged: (on) => _save(settings.copyWith(community: on)),
              ),
              SwitchListTile(
                title: Text(l10n.notifSettingsEvents),
                value: settings.events,
                onChanged: (on) => _save(settings.copyWith(events: on)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Draws the switches, or the loading or error state.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(notificationSettingsProvider);
    Widget body;
    if (settings.hasValue) {
      body = _buildSwitches(l10n, settings.value!);
    } else if (settings.hasError) {
      body = ErrorState(
        onRetry: () => ref.invalidate(notificationSettingsProvider),
      );
    } else {
      body = const LoadingState();
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notifSettingsTitle)),
      body: PageWidth(child: body),
    );
  }
}
