import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/hobby_look.dart';
import 'pattern_box.dart';

/// A photo from the assets, the web, or just picked, filling its parent.
/// Without a photo it shows the hobby club's pattern and icon.
class HobbyImage extends StatelessWidget {
  /// Creates the image. [path] is an asset path, a URL, a file
  /// path or null.
  /// [fit] is cover (fill the parent) unless the whole photo must show.
  const HobbyImage({
    super.key,
    required this.path,
    required this.hobbySlug,
    this.fit = BoxFit.cover,
  });

  final String? path;
  final String hobbySlug;
  final BoxFit fit;

  /// Picks the right image widget, or the placeholder.
  @override
  Widget build(BuildContext context) {
    final placeholder = _placeholder();
    final source = path ?? '';

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        errorBuilder: (context, error, stack) => placeholder,
      );
    }
    if (source.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: source,
        fit: fit,
        placeholder: (context, url) => placeholder,
        errorWidget: (context, url, error) => placeholder,
      );
    }
    if (source.isEmpty) return placeholder;
    // A photo just picked: in the browser it is a link, not a file.
    ImageProvider image = NetworkImage(source);
    if (!kIsWeb) image = FileImage(File(source));
    return Image(
      image: image,
      fit: fit,
      errorBuilder: (context, error, stack) => placeholder,
    );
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
