import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/hobby_look.dart';
import 'hobby_image.dart';
import 'pattern_box.dart';
import 'ticket.dart';

/// An event as a ticket. The [big] one has a photo; the small one has only its
/// date stub, in the club's color. Give a small one a height.
class EventTicket extends StatelessWidget {
  /// Creates the ticket. [startsAt] null draws an empty date (a new event).
  const EventTicket({
    super.key,
    required this.startsAt,
    required this.kind,
    required this.title,
    required this.place,
    required this.hobbySlug,
    required this.onTap,
    this.status,
    this.isGoing = false,
    this.imagePath,
    this.ribbon,
    this.big = false,
  });

  final DateTime? startsAt;
  final String kind; // for example "Workshop · 6:00 PM"
  final String title;
  final String place;
  final String hobbySlug;
  final String? status; // "9 spots left" or "You're going"
  final bool isGoing;
  final String? imagePath;
  final String? ribbon; // a label on the photo, for example "Next up"
  final VoidCallback? onTap;
  final bool big;

  /// Lays out the stub and the body.
  @override
  Widget build(BuildContext context) {
    final date = DateStub(day: startsAt, hobbySlug: hobbySlug);
    if (!big) {
      return Ticket(
        stubSize: AppSizes.ticketStub,
        onTap: onTap,
        stub: date,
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
          HobbyImage(path: imagePath, hobbySlug: hobbySlug),
          if (ribbon != null)
            PositionedDirectional(
              top: AppSpacing.md,
              start: AppSpacing.md,
              child: _buildRibbon(context),
            ),
        ],
      ),
      body: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox.square(
                dimension: AppSizes.ticketStub,
                child: date,
              ),
            ),
          ),
          Expanded(child: _buildDetails(context)),
        ],
      ),
    );
  }

  // The label on the photo.
  Widget _buildRibbon(BuildContext context) {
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
        child: Text(ribbon!, style: style.copyWith(color: AppColors.darkBrown)),
      ),
    );
  }

  // Kind, title, place, then the status.
  Widget _buildDetails(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.labelMedium!;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(kind,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
          Text(
            title,
            maxLines: big ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style:
                big ? theme.textTheme.titleLarge : theme.textTheme.titleMedium,
          ),
          Text(
            place,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
          if (status != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  isGoing
                      ? Icons.check_circle_rounded
                      : Icons.event_seat_rounded,
                  size: AppSizes.smallIcon,
                  color: isGoing
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    status!,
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

/// Weekday, day and month on the club's color; a calendar without a date.
class DateStub extends StatelessWidget {
  /// Creates the stub.
  const DateStub({super.key, required this.day, required this.hobbySlug});

  final DateTime? day;
  final String hobbySlug;

  /// Draws the date in the user's language.
  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!.localeName;
    final text = Theme.of(context).textTheme;
    final look = hobbyLook(hobbySlug);
    final small = text.labelMedium!.copyWith(color: look.ink);
    final date = day;

    return PatternBox(
      look: look,
      child: date == null
          ? Center(child: Icon(Icons.event_rounded, color: look.ink))
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(intl.DateFormat.E(locale).format(date), style: small),
                  Text(
                    intl.DateFormat.d(locale).format(date),
                    style: text.headlineMedium!.copyWith(
                      color: look.ink,
                      height: 1,
                    ),
                  ),
                  Text(intl.DateFormat.MMM(locale).format(date), style: small),
                ],
              ),
            ),
    );
  }
}
