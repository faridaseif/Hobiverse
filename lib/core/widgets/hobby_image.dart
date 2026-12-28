import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/hobby_look.dart';
import 'pattern_box.dart';

/// A photo from the app's assets or the web, filling its parent.
/// Without a photo it shows the hobby club's pattern and icon.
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

  // The club's color and pattern with its icon.
  Widget _placeholder() {
    final look = hobbyLook(hobbySlug);
    return PatternBox(
      look: look,
      child: Center(child: Icon(look.icon, color: look.ink)),
    );
  }
}
