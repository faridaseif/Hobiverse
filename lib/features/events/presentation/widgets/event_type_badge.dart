// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// The Workshop (terracotta) or Meetup (sage) pill.
class EventTypeBadge extends StatelessWidget {
  /// Creates the badge for an event type.
  const EventTypeBadge({super.key, required this.type});

  final EventType type;

  /// Draws the label in the color of its type.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWorkshop = type == EventType.workshop;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isWorkshop ? AppColors.terracottaDark : AppColors.sage,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        isWorkshop ? l10n.eventTypeWorkshop : l10n.eventTypeMeetup,
        style: Theme.of(context)
            .textTheme
            .labelSmall!
            .copyWith(color: AppColors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
