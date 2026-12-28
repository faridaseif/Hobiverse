// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/text_direction.dart';
import '../../../ai/data/models/translated_text.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../../../../core/widgets/page_width.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/widgets/community_dialogs.dart';
import '../../../community/presentation/widgets/person_row.dart';
import '../../../community/presentation/widgets/report_dialog.dart';
import '../../../location/presentation/widgets/app_map.dart';
import '../../data/models/event.dart';
import '../providers/event_details_provider.dart';
import '../widgets/event_details_ticket.dart';
import '../widgets/event_text.dart';
import 'create_event_screen.dart';
import 'events_map_screen.dart';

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

  // Runs the picked menu action.
  void _onMenu(String action, Event event) {
    if (action == 'edit') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CreateEventScreen(event: event)),
      );
    } else if (action == 'delete') {
      _delete();
    } else {
      showReportDialog(
        context,
        targetType: ReportTarget.event,
        targetId: event.id,
        title: AppLocalizations.of(context)!.communityReportEvent,
      );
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
    final me = ref.watch(communityCurrentUserProvider);
    final isMine = event.organizerId == me;
    final shown = ShownText.of(
      context,
      ref,
      type: TranslatedContent.event,
      id: event.id,
      title: event.title,
      body: event.description,
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          // The organizer can change or cancel the event; others can report it.
          PopupMenuButton<String>(
            tooltip: l10n.communityMoreActions,
            onSelected: (action) => _onMenu(action, event),
            itemBuilder: (_) => [
              if (isMine)
                PopupMenuItem(value: 'edit', child: Text(l10n.eventEdit)),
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
      body: PageWidth(
          child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(eventAttendeesProvider(widget.eventId));
          ref.invalidate(eventDetailsProvider(widget.eventId));
          await ref.read(eventDetailsProvider(widget.eventId).future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            EventDetailsTicket(event: event),
            TranslateButton(shown: shown),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              SectionHeader(title: l10n.eventAbout),
              const SizedBox(height: AppSpacing.xs),
              Text(
                shown.body,
                textDirection: directionOf(shown.body),
                style: theme.textTheme.bodyLarge,
              ),
            ],
            if (event.point != null) ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: AppSizes.smallMap,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: AppMap(
                    key: ValueKey('${event.lat},${event.lng}'),
                    center: event.point!,
                    zoom: 15,
                    interactive: false,
                    layers: [
                      MarkerLayer(
                        markers: [
                          mapPin(context, event.point!, selected: true)
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.eventOpenMap),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EventsMapScreen(focus: event),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: l10n.eventAttendees),
            ..._buildAttendees(l10n),
          ],
        ),
      )),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
              child: SizedBox(
                width: double.infinity,
                child: _buildRsvpButton(l10n, event),
              ),
            ),
          ),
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
