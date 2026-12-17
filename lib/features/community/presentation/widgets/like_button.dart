// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// A heart with the like count. Terracotta and filled when you liked it.
class LikeButton extends StatelessWidget {
  /// Creates the button. [onPressed] null shows the count only.
  const LikeButton({
    super.key,
    required this.liked,
    required this.count,
    required this.onPressed,
  });

  final bool liked;
  final int count;
  final VoidCallback? onPressed;

  /// Draws the heart and the count.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: liked ? l10n.communityUnlike : l10n.communityLike,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: liked
              ? AppColors.terracotta
              : Theme.of(context).colorScheme.onSurface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          visualDensity: VisualDensity.compact,
        ),
        icon: Icon(
          liked ? Icons.favorite : Icons.favorite_border,
          size: AppSizes.smallIcon,
        ),
        label: Text(l10n.communityLikeCount(count)),
      ),
    );
  }
}
