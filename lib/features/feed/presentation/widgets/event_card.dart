// Owner: M3.
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/feed_item.dart';

/// A wide card for an upcoming event: photo, type, date, title, place, spots.
class EventCard extends StatelessWidget {
  /// Creates the card. [placeName] is the governorate in the user's language.
  const EventCard({
    super.key,
    required this.event,
    required this.placeName,
    required this.hobbySlug,
    required this.hostName,
    required this.onTap,
  });

  final FeedItem event;
  final String placeName;
  final String hobbySlug;
  final String hostName;
  final VoidCallback onTap;

  /// Draws the photo beside the details.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final date = intl.DateFormat.MMMEd(l10n.localeName).add_jm();
    final isWorkshop = event.eventType == EventType.workshop;
    final spots = event.spotsLeft;
    final muted = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.wideCardHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: AppSizes.wideCardPhoto,
                child: HobbyImage(path: event.imagePath, hobbySlug: hobbySlug),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${isWorkshop ? l10n.eventWorkshop : l10n.eventMeetup}'
                        ' · ${date.format(event.startsAt!)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: AppSizes.smallIcon,
                            color: AppColors.terracotta,
                          ),
                          Expanded(
                            child: Text(
                              '$placeName · $hostName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted,
                            ),
                          ),
                        ],
                      ),
                      if (spots != null)
                        Text(
                          l10n.eventSpotsLeft(spots),
                          style: muted.copyWith(fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
