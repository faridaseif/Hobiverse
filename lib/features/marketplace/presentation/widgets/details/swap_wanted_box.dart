// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// "Or trade for": what the seller of a swap wants in return.
class SwapWantedBox extends StatelessWidget {
  /// Creates the box.
  const SwapWantedBox({super.key, required this.swapFor});

  final String swapFor;

  /// Draws the sand box.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.darkBrown,
            foregroundColor: AppColors.sand,
            child: Icon(Icons.swap_horiz_rounded),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.orTradeFor,
                  style: text.labelLarge!.copyWith(color: AppColors.darkBrown),
                ),
                Text(
                  swapFor,
                  style: text.titleMedium!.copyWith(color: AppColors.darkBrown),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
