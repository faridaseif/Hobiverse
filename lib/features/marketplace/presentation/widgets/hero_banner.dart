// Owner: M1.
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/presentation/screens/discovery_entry.dart';

/// "Discover your next hobby": opens the starter kits. The photo is a big
/// patch sewn on the corner.
class HeroBanner extends StatelessWidget {
  /// Creates the banner.
  const HeroBanner({super.key});

  static const _look = HobbyLook(
    AppColors.teal,
    AppColors.white,
    Icons.interests_rounded,
    HobbyPattern.rings,
  );

  /// Draws the text at the start and the patch at the end.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final number = intl.NumberFormat.decimalPattern(l10n.localeName);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: PatternBox(
        look: _look,
        child: Stack(
          children: [
            PositionedDirectional(
              end: -AppSpacing.xl,
              top: 0,
              bottom: 0,
              child: Center(
                child: SizedBox.square(
                  dimension: AppSizes.bannerHeight,
                  child: ClipPath(
                    clipper: const ShapeBorderClipper(shape: patchShape),
                    child: Image.asset(
                      'assets/images/banner.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      errorBuilder: (context, error, stack) => const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.md,
                AppSizes.bannerHeight - AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.heroTitle,
                    style: text.titleLarge!.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.heroSubtitle(l10n.priceEgp(number.format(500))),
                    style: text.bodySmall!.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sand,
                      foregroundColor: AppColors.darkBrown,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => openStarterKit(context),
                    child: Text(l10n.explore),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
