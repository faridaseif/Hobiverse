import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/hobby_look.dart';
import 'hobby_image.dart';
import 'hobby_patch.dart';
import 'pattern_box.dart';
import 'tap_scale.dart';

/// A hobby photo (or an icon) shaped like a patch, with its name.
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

  /// Draws the patch and the name; the selected one sits on its own color.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final look = hobbyLook(hobbySlug);

    return Semantics(
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: selected ? look.color : look.color.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: TapScale(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child:
                        AspectRatio(aspectRatio: 1, child: _buildPatch(look)),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: selected ? look.ink : null,
                    fontWeight: selected ? FontWeight.bold : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The photo (or the icon) cut in the shape of a patch.
  Widget _buildPatch(HobbyLook look) {
    return ClipPath(
      clipper: const ShapeBorderClipper(shape: patchShape),
      child: icon == null
          ? HobbyImage(path: imagePath, hobbySlug: hobbySlug)
          : PatternBox(look: look, child: Icon(icon, color: look.ink)),
    );
  }
}
