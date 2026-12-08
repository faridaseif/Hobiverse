import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../constants/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The SELL, SWAP or FREE pill shown on a listing photo.
class TypeBadge extends StatelessWidget {
  /// Creates the badge for a listing type.
  const TypeBadge({super.key, required this.type});

  final ListingType type;

  /// Draws the label in the color of its type.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var label = l10n.sellShort;
    var background = AppColors.terracotta;
    var foreground = AppColors.white;
    if (type == ListingType.swap) {
      label = l10n.priceSwap;
      background = AppColors.sand;
      foreground = AppColors.darkBrown;
    } else if (type == ListingType.giveaway) {
      label = l10n.priceFree;
      background = AppColors.sage;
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
        label.toUpperCase(),
        style: Theme.of(context)
            .textTheme
            .labelSmall!
            .copyWith(color: foreground, fontWeight: FontWeight.bold),
      ),
    );
  }
}
