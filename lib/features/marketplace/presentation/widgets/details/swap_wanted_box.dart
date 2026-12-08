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

  /// Draws the sand-tinted box.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sand.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          const Icon(Icons.swap_horiz, color: AppColors.terracotta),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.orTradeFor,
                  style: text.titleSmall,
                ),
                Text(swapFor, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
