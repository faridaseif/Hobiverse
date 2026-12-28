// Owner: M3.
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../core/widgets/ticket.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/feed_item.dart';

/// An upcoming event as a ticket. The [big] one has a photo; the small one has
/// only its date stub, in the club's color.
class EventTicket extends StatelessWidget {
  /// Creates the ticket. [placeName] is the governorate in the user's language.
  const EventTicket({
    super.key,
    required this.event,
    required this.placeName,
    required this.hobbySlug,
    required this.hostName,
    required this.onTap,
    this.big = false,
  });

  final FeedItem event;
  final String placeName;
  final String hobbySlug;
  final String hostName;
  final VoidCallback onTap;
  final bool big;

  /// Lays out the stub and the body.
  @override
  Widget build(BuildContext context) {
    if (!big) {
      return Ticket(
        stubSize: AppSizes.ticketStub,
        onTap: onTap,
        stub: _buildDate(context),
        body: _buildDetails(context),
      );
    }
    return Ticket(
      tall: true,
      stubSize: AppSizes.ticketPhoto,
      onTap: onTap,
      stub: Stack(
        fit: StackFit.expand,
        children: [
          HobbyImage(path: event.imagePath, hobbySlug: hobbySlug),
          PositionedDirectional(
            top: AppSpacing.md,
            start: AppSpacing.md,
            child: _buildLabel(context),
          ),
        ],
      ),
      body: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: AppSizes.ticketStub,
                height: AppSizes.ticketStub,
                child: _buildDate(context),
              ),
            ),
          ),
          Expanded(child: _buildDetails(context)),
        ],
      ),
    );
  }

  // "Next up" on the photo.
  Widget _buildLabel(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          AppLocalizations.of(context)!.feedNextUp,
          style: style.copyWith(color: AppColors.darkBrown),
        ),
      ),
    );
  }

  // Weekday, day and month on the club's color.
  Widget _buildDate(BuildContext context) {
    final locale = AppLocalizations.of(context)!.localeName;
    final text = Theme.of(context).textTheme;
    final look = hobbyLook(hobbySlug);
    final day = event.startsAt!;
    final small = text.labelMedium!.copyWith(color: look.ink);

    return PatternBox(
      look: look,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(intl.DateFormat.E(locale).format(day), style: small),
            Text(
              intl.DateFormat.d(locale).format(day),
              style: text.headlineMedium!.copyWith(color: look.ink, height: 1),
            ),
            Text(intl.DateFormat.MMM(locale).format(day), style: small),
          ],
        ),
      ),
    );
  }

  // Type and time, title, place and host, then the places left.
  Widget _buildDetails(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final time = intl.DateFormat.jm(l10n.localeName).format(event.startsAt!);
    final type = event.eventType == EventType.workshop
        ? l10n.eventWorkshop
        : l10n.eventMeetup;
    final spots = event.spotsLeft;
    final small = theme.textTheme.labelMedium!;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$type · $time', maxLines: 1, style: small),
          Text(
            event.title,
            maxLines: big ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style:
                big ? theme.textTheme.titleLarge : theme.textTheme.titleMedium,
          ),
          Text(
            '$placeName · $hostName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
          if (event.isMine || spots != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  event.isMine
                      ? Icons.check_circle_rounded
                      : Icons.event_seat_rounded,
                  size: AppSizes.smallIcon,
                  color: event.isMine
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    event.isMine
                        ? l10n.eventYouAreGoing
                        : l10n.eventSpotsLeft(spots!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: small.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
