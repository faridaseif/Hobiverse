// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// The Discussion, Question or Showcase pill on a post.
class PostTypeBadge extends StatelessWidget {
  /// Creates the badge for a post type.
  const PostTypeBadge({super.key, required this.type});

  final PostType type;

  /// Draws the label in the color of its type.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var label = l10n.communityTypeDiscussion;
    var background = AppColors.sand;
    var foreground = AppColors.darkBrown;
    if (type == PostType.question) {
      label = l10n.communityTypeQuestion;
      background = AppColors.sage;
      foreground = AppColors.white;
    } else if (type == PostType.showcase) {
      label = l10n.communityTypeShowcase;
      background = AppColors.terracottaDark;
      foreground = AppColors.white;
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
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall!
            .copyWith(color: foreground, fontWeight: FontWeight.bold),
      ),
    );
  }
}
