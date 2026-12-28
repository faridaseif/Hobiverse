// Owner: M4.
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/user_avatar.dart';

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
    if (image == null) return UserAvatar(name: name, radius: radius);
    return CircleAvatar(radius: radius, backgroundImage: image);
  }
}
