// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ai/data/models/translated_text.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/event_ticket.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../core/widgets/stamp.dart';
import '../../../../core/widgets/ticket.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../community/presentation/widgets/person_avatar.dart';
import '../../data/models/event.dart';
import '../providers/events_repository_provider.dart';
import 'event_spots_text.dart';
import 'event_text.dart';
import 'event_type_badge.dart';

/// The whole ticket on an event's page: photo, date, title, host and details.
/// It gets a stamp when you are going.
class EventDetailsTicket extends ConsumerWidget {
  /// Creates the ticket for [event].
  const EventDetailsTicket({super.key, required this.event});

  final Event event;

  /// Lays out the photo stub and the details under the tear line.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.watch(eventsRepositoryProvider);
    var slug = '';
    for (final hobby in ref.watch(communityHobbiesProvider).value ?? []) {
      if (hobby.id == event.hobbyId) slug = hobby.slug;
    }
    return Ticket(
      tall: true,
      stubSize: AppSizes.ticketHero,
      stub: Stack(
        fit: StackFit.expand,
        children: [
          HobbyImage(
            path: event.imagePath == null
                ? null
                : repository.getImageUrl(event.imagePath!),
            hobbySlug: slug,
          ),
          if (event.isGoing)
            PositionedDirectional(
              top: AppSpacing.lg,
              end: AppSpacing.lg,
              child: Stamp(label: l10n.eventYouAreGoing),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: _buildBody(context, ref, slug),
      ),
    );
  }

  // Date and title, the host, then when, where, price and places.
  Widget _buildBody(BuildContext context, WidgetRef ref, String slug) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    final place = governorateName(places, event.governorateId, isArabic);
    final organizer = ref.watch(memberNameProvider(event.organizerId));
    final look = hobbyLook(slug);
    final shown = ShownText.of(
      context,
      ref,
      type: TranslatedContent.event,
      id: event.id,
      title: event.title,
      body: event.description,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox.square(
                dimension: AppSizes.ticketStub,
                child: DateStub(day: event.startsAt, hobbySlug: slug),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      EventTypeBadge(type: event.type),
                      // The stamp already says that you are going.
                      if (!event.isGoing) EventSpotsText(event: event),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    shown.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: PersonAvatar(userId: event.organizerId, name: organizer),
          title: Text(l10n.eventOrganizedBy(organizer)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => openMemberPage(context, event.organizerId),
        ),
        _line(
          context,
          look,
          Icons.schedule_rounded,
          l10n.eventWhen,
          eventDateText(l10n, event.startsAt, event.endsAt),
        ),
        _line(
          context,
          look,
          Icons.place_rounded,
          l10n.eventWhere,
          place.isEmpty ? event.venue : '${event.venue}, $place',
        ),
        _line(
          context,
          look,
          Icons.payments_rounded,
          l10n.eventPrice,
          eventPriceText(l10n, event.price),
        ),
        _line(
          context,
          look,
          Icons.groups_rounded,
          l10n.eventPlaces,
          event.capacity == null
              ? '${l10n.eventNoLimit} · ${l10n.eventGoingCount(event.goingCount)}'
              : l10n.eventCapacityLine(event.goingCount, event.capacity!),
        ),
      ],
    );
  }

  // One detail: an icon on the club's color, a small label and the value.
  Widget _line(
    BuildContext context,
    HobbyLook look,
    IconData icon,
    String label,
    String value,
  ) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: look.color,
            foregroundColor: look.ink,
            child: Icon(icon, size: AppSizes.spinner),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.labelMedium),
                Text(value, style: text.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
