// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/event.dart';

/// "You're going", "Full", "3 spots left" or "5 going", in one short line.
class EventSpotsText extends StatelessWidget {
  /// Creates the line for [event].
  const EventSpotsText({super.key, required this.event});

  final Event event;

  /// Picks the most useful message for the event.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.labelMedium!;
    if (event.isGoing) {
      return Text(
        l10n.eventYouAreGoing,
        style: style.copyWith(color: AppColors.sage),
      );
    }
    if (event.isFull) {
      return Text(l10n.eventFull,
          style: style.copyWith(color: AppColors.error));
    }
    final left = event.spotsLeft;
    return Text(
      left == null
          ? l10n.eventGoingCount(event.goingCount)
          : l10n.eventSpotsLeft(left),
      style: style,
    );
  }
}
