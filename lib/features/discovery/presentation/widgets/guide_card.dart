// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/hobby_guide.dart';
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
    final text = Theme.of(context).textTheme;
    final look = hobbyLook(hobby.slug);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      child: TapScale(
        onTap: onTap,
        child: PatternBox(
          look: look,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Hero(
                  tag: 'guide-${hobby.id}',
                  child: PhotoPatch(
                    slug: hobby.slug,
                    size: AppSizes.patchLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hobby.name(isArabic),
                        style: text.titleLarge!.copyWith(color: look.ink),
                      ),
                      Text(
                        guide.title(isArabic),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium!.copyWith(color: look.ink),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${difficultyText(l10n, guide.difficulty)} · '
                        '${costRangeText(l10n, guide)}',
                        style: text.labelLarge!.copyWith(
                          color: look.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
