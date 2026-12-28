// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../community/presentation/widgets/community_dialogs.dart';
import '../../../community/presentation/widgets/person_avatar.dart';
import '../../../community/presentation/widgets/person_row.dart';
import '../../../community/presentation/widgets/post_photo.dart';
import '../../../community/presentation/widgets/report_dialog.dart';
import '../../data/models/event.dart';
import '../providers/event_details_provider.dart';
import '../providers/events_repository_provider.dart';
import '../widgets/event_spots_text.dart';
import '../widgets/event_text.dart';
import '../widgets/event_type_badge.dart';

/// One event: when, where, price, places, who is going, and the RSVP button.
class EventDetailsScreen extends ConsumerStatefulWidget {
  /// Creates the page for the event with [eventId].
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  /// Creates the state that remembers if the RSVP button is working.
  @override
  ConsumerState<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends ConsumerState<EventDetailsScreen> {
  bool _busy = false;

  // RSVPs or cancels, then says what happened.
  Future<void> _toggleRsvp(Event event) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref
          .read(eventDetailsProvider(widget.eventId).notifier)
          .toggleRsvp();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(
          event.isGoing ? l10n.eventRsvpCancelled : l10n.eventRsvpDone,
        ),
      ));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(eventErrorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Asks first, then deletes the event and goes back.
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await confirmDelete(
      context,
      title: l10n.eventDeleteQuestion,
      message: l10n.eventDeleteWarning,
    );
    if (!ok) return;
    try {
      await ref
          .read(eventDetailsProvider(widget.eventId).notifier)
          .deleteEvent();
      messenger.showSnackBar(SnackBar(content: Text(l10n.eventDeleted)));
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(eventErrorMessage(l10n, error))),
      );
    }
  }

  /// Draws the loading, error, cancelled or full page.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final details = ref.watch(eventDetailsProvider(widget.eventId));

    if (details.hasError && !details.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          onRetry: () => ref.invalidate(eventDetailsProvider(widget.eventId)),
        ),
      );
    }
    if (!details.hasValue) {
      return Scaffold(appBar: AppBar(), body: const LoadingState());
    }
    final event = details.value;
    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.event_busy_outlined,
          message: l10n.eventNotFound,
        ),
      );
    }
    return _buildPage(l10n, event);
  }

  // The photo, the details, the attendees and the RSVP button.
  Widget _buildPage(AppLocalizations l10n, Event event) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final me = ref.watch(communityCurrentUserProvider);
    final isMine = event.organizerId == me;
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    final place = governorateName(places, event.governorateId, isArabic);
    final repository = ref.watch(eventsRepositoryProvider);
    final organizer = ref.watch(memberNameProvider(event.organizerId));

    return Scaffold(
      appBar: AppBar(
        actions: [
          // The organizer can cancel the event; anyone else can report it.
          PopupMenuButton<String>(
            tooltip: l10n.communityMoreActions,
            onSelected: (_) => isMine
                ? _delete()
                : showReportDialog(
                    context,
                    targetType: ReportTarget.event,
                    targetId: event.id,
                    title: l10n.communityReportEvent,
                  ),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: isMine ? 'delete' : 'report',
                child: Text(
                  isMine ? l10n.eventDeleteAction : l10n.communityReport,
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(eventAttendeesProvider(widget.eventId));
          ref.invalidate(eventDetailsProvider(widget.eventId));
          await ref.read(eventDetailsProvider(widget.eventId).future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (event.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: SizedBox(
                  height: AppSizes.bannerHeight,
                  child: PostPhoto(
                    source: repository.getImageUrl(event.imagePath!),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                EventTypeBadge(type: event.type),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: EventSpotsText(event: event)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(event.title, style: theme.textTheme.titleLarge),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: PersonAvatar(name: organizer),
              title: Text(l10n.eventOrganizedBy(organizer)),
              onTap: () => openMemberPage(context, event.organizerId),
            ),
            _info(
              Icons.event_outlined,
              l10n.eventWhen,
              eventDateText(l10n, event.startsAt, event.endsAt),
            ),
            _info(
              Icons.place_outlined,
              l10n.eventWhere,
              place.isEmpty ? event.venue : '${event.venue}, $place',
            ),
            _info(
              Icons.payments_outlined,
              l10n.eventPrice,
              eventPriceText(l10n, event.price),
            ),
            _info(
              Icons.groups_outlined,
              l10n.eventPlaces,
              event.capacity == null
                  ? '${l10n.eventNoLimit} · ${l10n.eventGoingCount(event.goingCount)}'
                  : l10n.eventCapacityLine(event.goingCount, event.capacity!),
            ),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              SectionHeader(title: l10n.eventAbout),
              const SizedBox(height: AppSpacing.xs),
              Text(event.description, style: theme.textTheme.bodyLarge),
            ],
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: l10n.eventAttendees),
            ..._buildAttendees(l10n),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _buildRsvpButton(l10n, event),
        ),
      ),
    );
  }

  // "I'm going", "Cancel my RSVP", or a disabled "Full".
  Widget _buildRsvpButton(AppLocalizations l10n, Event event) {
    if (event.isGoing) {
      return OutlinedButton.icon(
        onPressed: _busy ? null : () => _toggleRsvp(event),
        icon: const Icon(Icons.event_busy_outlined),
        label: Text(l10n.eventCancelRsvp),
      );
    }
    return AppButton(
      label: event.isFull ? l10n.eventFull : l10n.eventRsvp,
      icon: Icons.event_available_outlined,
      isLoading: _busy,
      onPressed: event.isFull ? null : () => _toggleRsvp(event),
    );
  }

  // One detail: an icon, a small label and the value.
  Widget _info(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label, style: theme.textTheme.labelMedium),
      subtitle: Text(value, style: theme.textTheme.bodyMedium),
    );
  }

  // A row per attendee, or the loading, error or empty state.
  List<Widget> _buildAttendees(AppLocalizations l10n) {
    final attendees = ref.watch(eventAttendeesProvider(widget.eventId));
    if (attendees.hasError && !attendees.isLoading) {
      return [
        ErrorState(
          onRetry: () => ref.invalidate(eventAttendeesProvider(widget.eventId)),
        ),
      ];
    }
    final ids = attendees.value;
    if (ids == null) return const [LoadingState()];
    if (ids.isEmpty) {
      return [
        EmptyState(
          icon: Icons.people_outline,
          message: l10n.eventNoAttendees,
        ),
      ];
    }
    return [
      for (final id in ids) PersonRow(key: ValueKey(id), userId: id),
    ];
  }
}
