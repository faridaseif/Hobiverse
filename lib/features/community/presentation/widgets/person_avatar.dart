// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

/// A person's photo, or the first letter of their name on their own color.
class PersonAvatar extends ConsumerWidget {
  /// Creates the avatar of [userId], who is called [name].
  const PersonAvatar({
    super.key,
    required this.userId,
    required this.name,
    this.radius,
  });

  final String userId;
  final String name;
  final double? radius;

  /// Draws the shared avatar.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return UserAvatar(
      name: name,
      imageUrl: ref.watch(userPhotoProvider(userId)),
      radius: radius ?? AppSizes.avatarRadius * 2,
    );
  }
}
