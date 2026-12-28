// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../notifications/presentation/widgets/notifications_bell.dart';
import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../providers/feed_providers.dart';

/// The name of the app, a greeting, and what is waiting for you this week.
class FeedTopBar extends ConsumerWidget {
  /// Creates the bar.
  const FeedTopBar({super.key});

  // "Good evening, Farida", or the tagline until the name is loaded.
  String _greeting(AppLocalizations l10n, String name) {
    if (name.isEmpty) return l10n.tagline;
    final first = name.split(' ').first;
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return l10n.feedMorning(first);
    if (hour >= 12 && hour < 17) return l10n.feedAfternoon(first);
    return l10n.feedEvening(first);
  }

  // Your events that start in the next seven days.
  int _eventsThisWeek(WidgetRef ref) {
    final end = DateTime.now().add(const Duration(days: 7));
    var count = 0;
    for (final event in ref.watch(feedEventsProvider).value ?? []) {
      if (event.startsAt!.isBefore(end)) count++;
    }
    return count;
  }

  /// Draws the logo row, then the greeting.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = ref.watch(myProfileProvider).value?.displayName ?? '';
    final clubs = ref.watch(myHobbiesProvider).value?.length ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HobbyPatch(
              look: hobbyLook('art'),
              size: AppSizes.heartButton,
              icon: Icons.favorite_rounded,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(l10n.appTitle, style: theme.textTheme.titleLarge),
            ),
            const NotificationsBell(),
            const SizedBox(width: AppSpacing.xs),
            const ThemeToggleButton(),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(_greeting(l10n, name), style: theme.textTheme.headlineMedium),
        if (clubs > 0)
          Text(
            '${l10n.feedClubs(clubs)} · '
            '${l10n.feedEventsSoon(_eventsThisWeek(ref))}',
            style: theme.textTheme.bodyMedium,
          ),
      ],
    );
  }
}
