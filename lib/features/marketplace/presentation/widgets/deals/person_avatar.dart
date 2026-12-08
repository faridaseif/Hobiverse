// Owner: M1.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';

/// A round sand avatar: the photo, or the first letter of the name.
class PersonAvatar extends StatelessWidget {
  /// Creates the avatar.
  const PersonAvatar({super.key, required this.name, this.avatarUrl});

  final String name;
  final String? avatarUrl;

  /// Draws the circle.
  @override
  Widget build(BuildContext context) {
    final url = avatarUrl ?? '';
    return CircleAvatar(
      backgroundColor: AppColors.sand,
      foregroundColor: AppColors.darkBrown,
      foregroundImage: url.isEmpty ? null : CachedNetworkImageProvider(url),
      child: Text(name.isEmpty ? '' : name.substring(0, 1)),
    );
  }
}
