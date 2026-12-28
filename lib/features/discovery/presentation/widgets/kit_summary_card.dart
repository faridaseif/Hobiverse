// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/starter_kit.dart';
import 'discovery_format.dart';

/// A sage card: how much of the budget the kit uses, with a bar.
class KitSummaryCard extends StatelessWidget {
  /// Creates the card for [kit].
  const KitSummaryCard({super.key, required this.kit});

  final StarterKit kit;

  /// Draws the total, the bar and what is left.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final used = kit.budget <= 0 ? 0.0 : kit.total / kit.budget;

    return Card(
      margin: EdgeInsets.zero,
      child: PatternBox(
        look: hobbyLook('plants'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.kitTotal(
                  formatEgp(l10n, kit.total),
                  formatEgp(l10n, kit.budget),
                ),
                style: text.titleLarge!.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: used.clamp(0, 1).toDouble(),
                  minHeight: AppSpacing.sm,
                  color: AppColors.sand,
                  backgroundColor: AppColors.white.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.kitLeft(formatEgp(l10n, kit.left)),
                style: text.labelLarge!.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
