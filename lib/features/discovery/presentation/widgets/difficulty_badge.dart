// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import 'discovery_format.dart';

/// A small pill: sage for easy, sand for medium, terracotta for hard.
class DifficultyBadge extends StatelessWidget {
  /// Creates the badge for a difficulty from 1 to 3.
  const DifficultyBadge({super.key, required this.difficulty});

  final int difficulty;

  /// Draws the level name in the color of the level.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var background = AppColors.sage;
    var foreground = AppColors.white;
    if (difficulty == 2) {
      background = AppColors.sand;
      foreground = AppColors.darkBrown;
    } else if (difficulty >= 3) {
      background = AppColors.terracottaDark;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        difficultyText(l10n, difficulty),
        style: Theme.of(context)
            .textTheme
            .labelSmall!
            .copyWith(color: foreground, fontWeight: FontWeight.bold),
      ),
    );
  }
}
