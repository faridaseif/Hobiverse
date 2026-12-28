// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/my_events_provider.dart';
import '../widgets/event_card.dart';
import 'event_details_screen.dart';
import 'events_screen.dart';

/// Opens [MyEventsScreen] from any feature.
void openMyEvents(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const MyEventsScreen()),
  );
}

/// The events you are going to or organizing.
class MyEventsScreen extends ConsumerWidget {
  /// Creates the screen.
  const MyEventsScreen({super.key});

  /// Draws the cards, or the loading, error or empty state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final events = ref.watch(myEventsProvider);
    final items = events.value;
    Widget body;
    if (events.hasError && !events.isLoading) {
      body = ErrorState(onRetry: () => ref.invalidate(myEventsProvider));
    } else if (items == null) {
      body = const LoadingState();
    } else if (items.isEmpty) {
      body = EmptyState(
        icon: Icons.event_outlined,
        message: l10n.myEventsNone,
        actionLabel: l10n.eventsTitle,
        onAction: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EventsScreen()),
        ),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: items.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: EventCard(
            key: ValueKey(items[index].id),
            big: index == 0,
            event: items[index],
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => EventDetailsScreen(eventId: items[index].id),
            )),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myEvents)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: body,
        ),
      ),
    );
  }
}
