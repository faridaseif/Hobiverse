// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/event_ticket.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../events/presentation/screens/event_details_screen.dart';
import '../../../events/presentation/screens/events_screen.dart';
import '../../../marketplace/presentation/providers/governorate_options_provider.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/models/feed_item.dart';
import '../providers/feed_providers.dart';
import 'section_state.dart';

/// "Upcoming events": the next one as a big ticket, the others in a row.
class EventsSection extends ConsumerWidget {
  /// Creates the section.
  const EventsSection({super.key});

  // The ticket for one event, with its names looked up.
  Widget _ticket(
    BuildContext context,
    WidgetRef ref,
    FeedItem event, {
    bool big = false,
  }) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var placeName = '';
    for (final place in ref.watch(governorateOptionsProvider).value ?? []) {
      if (place.id == event.governorateId) {
        placeName = isArabic ? place.nameAr : place.nameEn;
      }
    }
    final l10n = AppLocalizations.of(context)!;
    final time = intl.DateFormat.jm(l10n.localeName).format(event.startsAt!);
    final type = event.eventType == EventType.workshop
        ? l10n.eventWorkshop
        : l10n.eventMeetup;
    final spots = event.spotsLeft;
    return EventTicket(
      key: ValueKey(event.id),
      big: big,
      ribbon: big ? l10n.feedNextUp : null,
      startsAt: event.startsAt,
      kind: '$type · $time',
      title: event.title,
      place: '$placeName · ${ref.watch(userNameProvider(event.authorId))}',
      hobbySlug: hobbyOf(ref, event.hobbyId)?.slug ?? '',
      imagePath: event.imagePath,
      isGoing: event.isMine,
      status: event.isMine
          ? l10n.eventYouAreGoing
          : (spots == null ? null : l10n.eventSpotsLeft(spots)),
      onTap: () =>
          openAboveTabs(context, EventDetailsScreen(eventId: event.id)),
    );
  }

  /// Draws the header and the tickets.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final events = ref.watch(feedEventsProvider);
    final state = sectionState(events, l10n, l10n.feedNoEvents);
    final items = events.value ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.feedUpcomingEvents,
          trailing: TextButton(
            onPressed: () => openAboveTabs(context, const EventsScreen()),
            child: Text(l10n.seeAll),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (state != null)
          state
        else
          _ticket(context, ref, items[0], big: true),
        if (items.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            // Taller when the reader uses large text.
            height:
                MediaQuery.textScalerOf(context).scale(AppSizes.ticketHeight),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: items.length - 1,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child: SizedBox(
                  width: AppSizes.ticketWidth,
                  child: _ticket(context, ref, items[index + 1]),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
