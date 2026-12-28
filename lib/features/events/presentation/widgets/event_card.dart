// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/event_ticket.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../data/models/event.dart';
import '../providers/events_repository_provider.dart';
import 'event_text.dart';

/// Fills the shared ticket with one event: type, time, price, place, spots.
class EventCard extends ConsumerWidget {
  /// Creates the ticket. A [big] one also shows the photo.
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.big = false,
  });

  final Event event;
  final VoidCallback onTap;
  final bool big;

  /// Looks up the names, then draws the ticket.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    final repository = ref.watch(eventsRepositoryProvider);
    final place = governorateName(places, event.governorateId, isArabic);
    final time = intl.DateFormat.jm(l10n.localeName).format(event.startsAt);
    final type = event.type == EventType.workshop
        ? l10n.eventWorkshop
        : l10n.eventMeetup;
    var slug = '';
    for (final hobby in ref.watch(communityHobbiesProvider).value ?? []) {
      if (hobby.id == event.hobbyId) slug = hobby.slug;
    }

    final ticket = EventTicket(
      big: big,
      startsAt: event.startsAt,
      kind: '$type · $time · ${eventPriceText(l10n, event.price)}',
      title: event.title,
      place: place.isEmpty ? event.venue : '${event.venue}, $place',
      hobbySlug: slug,
      imagePath: event.imagePath == null
          ? null
          : repository.getImageUrl(event.imagePath!),
      isGoing: event.isGoing,
      status: eventStatusText(l10n, event),
      onTap: onTap,
    );
    if (big) return ticket;
    return SizedBox(
      // Taller when the reader uses large text.
      height: MediaQuery.textScalerOf(context).scale(AppSizes.ticketHeight),
      child: ticket,
    );
  }
}
