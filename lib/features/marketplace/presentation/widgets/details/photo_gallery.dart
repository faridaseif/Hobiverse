// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/hobby_image.dart';
import 'details_helpers.dart';

/// The swipeable photos with dots at the bottom.
class PhotoGallery extends StatefulWidget {
  /// Creates the gallery. The first photo flies in when [heroTag] is set.
  const PhotoGallery({
    super.key,
    required this.paths,
    required this.hobbySlug,
    this.heroTag,
  });

  final List<String> paths;
  final String hobbySlug;
  final String? heroTag;

  /// Creates the state that remembers the current page.
  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  int _page = 0;

  /// Draws the pages and, for more than one photo, the dots.
  @override
  Widget build(BuildContext context) {
    final count = widget.paths.isEmpty ? 1 : widget.paths.length;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: count,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) => _buildPhoto(index),
        ),
        if (count > 1)
          Positioned(
            left: 0,
            right: 0,
            // Stay above the sheet that overlaps the photo.
            bottom: DetailsSizes.sheetRadius + AppSpacing.sm,
            child: _buildDots(count),
          ),
      ],
    );
  }

  // One photo, or the hobby placeholder when there is none.
  Widget _buildPhoto(int index) {
    final image = HobbyImage(
      path: widget.paths.isEmpty ? null : widget.paths[index],
      hobbySlug: widget.hobbySlug,
    );
    if (index != 0 || widget.heroTag == null) return image;
    return Hero(tag: widget.heroTag!, child: image);
  }

  // The current page is a terracotta pill, the others are cream circles.
  Widget _buildDots(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
            width: i == _page ? DetailsSizes.activeDot : DetailsSizes.dot,
            height: DetailsSizes.dot,
            decoration: BoxDecoration(
              color: i == _page ? AppColors.terracotta : AppColors.cream,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
      ],
    );
  }
}
