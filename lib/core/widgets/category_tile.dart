import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'hobby_image.dart';

/// A white square tile with a hobby photo (or an icon) and its name.
class CategoryTile extends StatelessWidget {
  /// Creates the tile. Give [icon] instead of a photo for tiles like "More".
  const CategoryTile({
    super.key,
    required this.label,
    required this.onTap,
    this.imagePath,
    this.hobbySlug = '',
    this.icon,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final String? imagePath;
  final String hobbySlug;
  final IconData? icon;
  final bool selected;

  /// Draws the tile, with a terracotta border when selected.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: selected ? AppColors.terracotta : Colors.transparent,
          width: AppSizes.borderWidth,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: icon == null
                      ? HobbyImage(path: imagePath, hobbySlug: hobbySlug)
                      : ColoredBox(
                          color: AppColors.sand.withValues(alpha: 0.4),
                          child: Icon(icon, color: AppColors.terracotta),
                        ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
