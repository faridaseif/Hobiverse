// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/event.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/events_filter_bar.dart';
import 'create_event_screen.dart';
import 'event_details_screen.dart';
import 'events_map_screen.dart';

/// Upcoming workshops and meetups across Egypt, with filters.
class EventsScreen extends ConsumerWidget {
  /// Creates the screen.
  const EventsScreen({super.key});

  // Loads the list again with the same filters.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(eventsProvider);
    try {
      await ref.read(eventsProvider.future);
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // Removes the hobby and governorate filters, keeping the type.
  Future<void> _clearFilters(WidgetRef ref) async {
    final events = ref.read(eventsProvider.notifier);
    try {
      await events.setFilters(type: events.type);
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // The cards, or the loading, error or empty state.
  List<Widget> _buildList(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final events = ref.watch(eventsProvider);
    if (events.hasError && !events.isLoading) {
      return [ErrorState(onRetry: () => _refresh(ref))];
    }
    final items = events.value;
    if (items == null) return const [LoadingState()];
    if (items.isEmpty) {
      final hasFilters = ref.read(eventsProvider.notifier).hasFilters;
      return [
        EmptyState(
          icon: Icons.event_busy_outlined,
          message: l10n.eventsNone,
          actionLabel: hasFilters ? l10n.clearFilters : null,
          onAction: hasFilters ? () => _clearFilters(ref) : null,
        ),
      ];
    }
    // Two tickets beside each other in a wide window.
    if (MediaQuery.sizeOf(context).width >= AppSizes.twoPanels) {
      return [
        _buildCard(context, items.first, big: true),
        for (var i = 1; i < items.length; i += 2)
          Row(
            key: ValueKey(items[i].id),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildCard(context, items[i])),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: i + 1 < items.length
                    ? _buildCard(context, items[i + 1])
                    : const SizedBox(),
              ),
            ],
          ),
      ];
    }
    return [
      for (final event in items)
        _buildCard(context, event, big: event == items.first),
    ];
  }

  // One event. The next one is [big]: it gets the photo.
  Widget _buildCard(BuildContext context, Event event, {bool big = false}) {
    return Padding(
      key: ValueKey(event.id),
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: EventCard(
        big: big,
        event: event,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => EventDetailsScreen(eventId: event.id),
        )),
      ),
    );
  }

  /// Draws the filters, the list and the "Create event" button.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.eventsTitle),
        actions: [
          IconButton(
            tooltip: l10n.eventsMap,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EventsMapScreen()),
            ),
          ),
          const ThemeToggleButton(),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: PageWidth(
          wide: true,
          child: RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView(
              // Room under the last card for the "Create event" button.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSizes.fabClearance,
              ),
              children: [
                const EventsFilterBar(),
                const SizedBox(height: AppSpacing.md),
                ..._buildList(context, ref),
              ],
            ),
          )),
      floatingActionButton: SizedBox(
        height: AppSizes.smallFabHeight,
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.terracottaDark,
          foregroundColor: AppColors.white,
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add, size: AppSizes.smallIcon),
          label: Text(l10n.eventsCreate),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateEventScreen()),
          ),
        ),
      ),
    );
  }
}
