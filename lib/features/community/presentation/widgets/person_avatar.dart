// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/user_avatar.dart';

/// The first letter of a person's name on their own color.
class PersonAvatar extends StatelessWidget {
  /// Creates the avatar for [name].
  const PersonAvatar({super.key, required this.name, this.radius});

  final String name;
  final double? radius;

  /// Draws the shared avatar.
  @override
  Widget build(BuildContext context) {
    return UserAvatar(name: name, radius: radius ?? AppSizes.avatarRadius * 2);
  }
}
