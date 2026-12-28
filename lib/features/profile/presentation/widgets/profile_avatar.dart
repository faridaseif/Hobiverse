// Owner: M4.
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// A round photo, or the first letter of the name when there is none.
class ProfileAvatar extends StatelessWidget {
  /// Creates the avatar. [url] is a web link, or a file path in mock mode.
  const ProfileAvatar({
    super.key,
    required this.url,
    required this.name,
    this.radius = AppSizes.profileAvatarRadius,
  });

  final String? url;
  final String name;
  final double radius;

  /// Draws the photo or the letter.
  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    final link = url;
    if (link != null && link.startsWith('http')) {
      image = CachedNetworkImageProvider(link);
    } else if (link != null && kIsWeb) {
      image = NetworkImage(link); // in the browser a picked photo is a link
    } else if (link != null) {
      image = FileImage(File(link));
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.sand,
      foregroundColor: AppColors.darkBrown,
      backgroundImage: image,
      child: image == null
          ? Text(
              name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
              style: radius < AppSizes.profileAvatarRadius
                  ? Theme.of(context).textTheme.titleMedium
                  : Theme.of(context).textTheme.headlineMedium,
            )
          : null,
    );
  }
}
