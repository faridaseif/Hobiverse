// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/widgets/post_photo.dart';
import '../../data/models/event.dart';
import '../providers/events_repository_provider.dart';
import 'event_spots_text.dart';
import 'event_text.dart';
import 'event_type_badge.dart';

/// A rounded card with the photo, type, price, title, time, place and spots.
class EventCard extends ConsumerWidget {
  /// Creates the card for [event].
  const EventCard({super.key, required this.event, required this.onTap});

  final Event event;
  final VoidCallback onTap;

  /// Draws the card.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    final repository = ref.watch(eventsRepositoryProvider);
    final place = governorateName(places, event.governorateId, isArabic);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (event.imagePath != null)
              SizedBox(
                height: AppSizes.wideCardHeight,
                child: PostPhoto(
                  source: repository.getImageUrl(event.imagePath!),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      EventTypeBadge(type: event.type),
                      const Spacer(),
                      Text(
                        eventPriceText(l10n, event.price),
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(event.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  _line(
                    theme,
                    Icons.event_outlined,
                    eventDateText(l10n, event.startsAt, event.endsAt),
                  ),
                  _line(
                    theme,
                    Icons.place_outlined,
                    place.isEmpty ? event.venue : '${event.venue}, $place',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  EventSpotsText(event: event),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // A small icon and one line of text that can wrap.
  Widget _line(ThemeData theme, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.smallIcon),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
