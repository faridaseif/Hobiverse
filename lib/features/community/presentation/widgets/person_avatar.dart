// Owner: M2. Feature-local until the shared UserAvatar (M3) is ready.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// A sand circle with the first letter of the person's name.
class PersonAvatar extends StatelessWidget {
  /// Creates the avatar for [name].
  const PersonAvatar({super.key, required this.name, this.radius});

  final String name;
  final double? radius;

  /// Draws the circle and the letter.
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.sand,
      foregroundColor: AppColors.darkBrown,
      child: Text(name.isEmpty ? '?' : name.substring(0, 1).toUpperCase()),
    );
  }
}
