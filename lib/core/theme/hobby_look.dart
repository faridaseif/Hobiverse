import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The pattern printed on a club's color.
enum HobbyPattern { dots, stripes, checks, waves, zigzag, rings }

/// How a hobby club looks everywhere: its color, icon and pattern.
class HobbyLook {
  /// Creates a look. [ink] is the color of text and icons on [color].
  const HobbyLook(this.color, this.ink, this.icon, this.pattern);

  final Color color;
  final Color ink;
  final IconData icon;
  final HobbyPattern pattern;
}

const _light = AppColors.white;
const _dark = AppColors.darkBrown;

const _looks = {
  'art': HobbyLook(AppColors.terracottaDark, _light, Icons.palette_rounded,
      HobbyPattern.waves),
  'baking': HobbyLook(
      AppColors.sand, _dark, Icons.bakery_dining_rounded, HobbyPattern.checks),
  'crafts': HobbyLook(
      AppColors.olive, _light, Icons.content_cut_rounded, HobbyPattern.stripes),
  'crochet': HobbyLook(
      AppColors.mustard, _dark, Icons.gesture_rounded, HobbyPattern.zigzag),
  'gaming': HobbyLook(AppColors.plum, _light, Icons.sports_esports_rounded,
      HobbyPattern.checks),
  'lego': HobbyLook(
      AppColors.brick, _light, Icons.extension_rounded, HobbyPattern.dots),
  'music': HobbyLook(
      AppColors.teal, _light, Icons.music_note_rounded, HobbyPattern.waves),
  'photography': HobbyLook(
      AppColors.denim, _light, Icons.photo_camera_rounded, HobbyPattern.rings),
  'plants': HobbyLook(AppColors.sage, _light, Icons.local_florist_rounded,
      HobbyPattern.stripes),
  'sports': HobbyLook(AppColors.apricot, _dark, Icons.sports_tennis_rounded,
      HobbyPattern.rings),
};

/// The look of the hobby with this slug, or a neutral one.
HobbyLook hobbyLook(String slug) {
  return _looks[slug] ??
      const HobbyLook(
          AppColors.sand, _dark, Icons.interests_rounded, HobbyPattern.dots);
}
