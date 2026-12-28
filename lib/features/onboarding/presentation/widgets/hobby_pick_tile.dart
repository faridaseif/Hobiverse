// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/category_tile.dart';
import '../../../discovery/data/models/hobby.dart';

/// A hobby photo tile that can be picked: terracotta border and a check.
class HobbyPickTile extends StatelessWidget {
  /// Creates the tile for [hobby].
  const HobbyPickTile({
    super.key,
    required this.hobby,
    required this.selected,
    required this.onTap,
  });

  final Hobby hobby;
  final bool selected;
  final VoidCallback onTap;

  /// Draws the shared CategoryTile with a check in the corner when picked.
  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Semantics(
      selected: selected,
      button: true,
      child: Stack(
        children: [
          Positioned.fill(
            child: CategoryTile(
              label: hobby.name(isArabic),
              imagePath: hobby.imagePath,
              hobbySlug: hobby.slug,
              selected: selected,
              onTap: onTap,
            ),
          ),
          if (selected)
            const PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.sm,
              child: CircleAvatar(
                radius: AppSizes.avatarRadius,
                backgroundColor: AppColors.terracotta,
                foregroundColor: AppColors.white,
                child: Icon(Icons.check, size: AppSizes.smallIcon * 0.8),
              ),
            ),
        ],
      ),
    );
  }
}
