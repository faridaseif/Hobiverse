// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/hobby_guide.dart';
import 'difficulty_badge.dart';
import 'discovery_format.dart';

/// A wide white card: the hobby photo beside its name, guide title,
/// level and starting cost.
class GuideCard extends StatelessWidget {
  /// Creates the card.
  const GuideCard({
    super.key,
    required this.hobby,
    required this.guide,
    required this.onTap,
  });

  final Hobby hobby;
  final HobbyGuide guide;
  final VoidCallback onTap;

  /// Draws the card.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      elevation: AppSizes.cardElevation,
      shadowColor: AppColors.darkBrown.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.wideCardHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: AppSizes.wideCardPhoto,
                child: Hero(
                  tag: 'guide-${hobby.id}',
                  child: HobbyImage(
                    path: hobby.imagePath,
                    hobbySlug: hobby.slug,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        hobby.name(isArabic),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        guide.title(isArabic),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          DifficultyBadge(difficulty: guide.difficulty),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              costRangeText(l10n, guide),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium!.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
