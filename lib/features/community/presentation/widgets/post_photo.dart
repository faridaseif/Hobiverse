// Owner: M2.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/hobby_image.dart';

/// A post photo from the assets, the web, or a file just picked on the phone.
class PostPhoto extends StatelessWidget {
  /// Creates the photo. [source] is an asset path, a URL or a file path.
  const PostPhoto({super.key, required this.source});

  final String source;

  /// Picks the right image widget for the source.
  @override
  Widget build(BuildContext context) {
    if (source.startsWith('assets/') || source.startsWith('http')) {
      return HobbyImage(path: source, hobbySlug: '');
    }
    const missing = HobbyImage(path: null, hobbySlug: '');
    // In the browser a picked photo is a link, not a file.
    if (kIsWeb) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => missing,
      );
    }
    return Image.file(
      File(source),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => missing,
    );
  }
}
