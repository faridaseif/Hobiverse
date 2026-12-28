import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'hobby_image.dart';

/// A round profile photo, or the first letter of the name on sand.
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
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.sand,
      foregroundColor: AppColors.darkBrown,
      child: Text(
        name.isEmpty ? '' : name.substring(0, 1).toUpperCase(),
        style: Theme.of(context)
            .textTheme
            .titleSmall!
            .copyWith(color: AppColors.darkBrown),
      ),
    );
  }
}
