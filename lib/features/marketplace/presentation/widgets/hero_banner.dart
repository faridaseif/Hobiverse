// Owner: M1.
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// "Discover your next hobby" over the photo, faded into warm colors.
class HeroBanner extends StatelessWidget {
  /// Creates the banner.
  const HeroBanner({super.key});

  /// Draws the photo, a see-through gradient over it, then the text.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final number = intl.NumberFormat.decimalPattern(l10n.localeName);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        color: AppColors.darkBrown, // shows if the photo cannot load
        constraints: const BoxConstraints(minHeight: AppSizes.bannerHeight),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/banner.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const SizedBox(),
              ),
            ),
            // Solid enough behind the text, clear over the paints.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      AppColors.darkBrown.withValues(alpha: 0.92),
                      AppColors.darkBrown.withValues(alpha: 0.75),
                      AppColors.terracotta.withValues(alpha: 0.35),
                      AppColors.terracotta.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.45, 0.7, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.heroTitle,
                          style: text.titleLarge!.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.heroSubtitle(l10n.priceEgp(number.format(500))),
                          style: text.bodySmall!.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.sand,
                            foregroundColor: AppColors.darkBrown,
                            shape: const StadiumBorder(),
                          ),
                          // TODO(M1): open M3's starter kits when they exist.
                          onPressed: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.starterKitsSoon)),
                          ),
                          child: Text(l10n.explore),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
