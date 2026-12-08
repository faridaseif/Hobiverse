import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A photo from the app's assets or the web, filling its parent.
/// Without a photo it shows a soft tinted icon for the hobby.
class HobbyImage extends StatelessWidget {
  /// Creates the image. [path] is an asset path, a URL or null.
  const HobbyImage({super.key, required this.path, required this.hobbySlug});

  final String? path;
  final String hobbySlug;

  /// Picks Image.asset, CachedNetworkImage or the placeholder.
  @override
  Widget build(BuildContext context) {
    final placeholder = _placeholder();
    final source = path ?? '';

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => placeholder,
      );
    }
    if (source.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: source,
        fit: BoxFit.cover,
        placeholder: (context, url) => placeholder,
        errorWidget: (context, url, error) => placeholder,
      );
    }
    return placeholder;
  }

  // The hobby's icon on a light tint of one of the brand colors.
  Widget _placeholder() {
    const looks = {
      'art': (Icons.palette_outlined, AppColors.terracotta),
      'baking': (Icons.cake_outlined, AppColors.sand),
      'crafts': (Icons.handyman_outlined, AppColors.sage),
      'crochet': (Icons.gesture, AppColors.terracotta),
      'gaming': (Icons.sports_esports_outlined, AppColors.sage),
      'lego': (Icons.extension_outlined, AppColors.sand),
      'music': (Icons.music_note_outlined, AppColors.terracotta),
      'photography': (Icons.camera_alt_outlined, AppColors.sage),
      'plants': (Icons.local_florist_outlined, AppColors.sage),
      'sports': (Icons.sports_tennis_outlined, AppColors.sand),
    };
    final look = looks[hobbySlug] ?? (Icons.interests_outlined, AppColors.sand);

    return ColoredBox(
      color: look.$2.withValues(alpha: 0.25),
      child: Center(child: Icon(look.$1, color: look.$2)),
    );
  }
}
