import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'hobby_image.dart';

/// A round profile photo, or the first letter of the name on a club color.
class UserAvatar extends StatelessWidget {
  /// Creates the avatar. [imageUrl] is a URL or asset path, or null.
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = AppSizes.avatarRadius * 2,
  });

  final String name;
  final String? imageUrl;
  final double radius;

  // The same person always gets the same color.
  Color _color() {
    const colors = [
      AppColors.sand,
      AppColors.mustard,
      AppColors.apricot,
      AppColors.sage,
      AppColors.teal,
      AppColors.plum,
    ];
    var sum = 0;
    for (final unit in name.codeUnits) {
      sum += unit;
    }
    return colors[sum % colors.length];
  }

  /// Draws the photo, or the initial when there is none.
  @override
  Widget build(BuildContext context) {
    final url = imageUrl ?? '';
    if (url.isNotEmpty) {
      return ClipOval(
        child: SizedBox.square(
          dimension: radius * 2,
          child: HobbyImage(path: url, hobbySlug: ''),
        ),
      );
    }
    final color = _color();
    final isDark =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    final ink = isDark ? AppColors.white : AppColors.darkBrown;
    final text = Theme.of(context).textTheme;
    var style = text.titleSmall!;
    if (radius <= AppSizes.avatarRadius) style = text.labelSmall!;
    if (radius >= AppSizes.profileAvatarRadius) style = text.headlineMedium!;
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      foregroundColor: ink,
      child: Text(
        name.isEmpty ? '' : name.substring(0, 1).toUpperCase(),
        style: style.copyWith(color: ink),
      ),
    );
  }
}
