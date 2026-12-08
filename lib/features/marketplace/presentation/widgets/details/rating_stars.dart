// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import 'details_helpers.dart';

/// Five sand-colored stars filled up to [rating].
class RatingStars extends StatelessWidget {
  /// Creates the stars.
  const RatingStars({super.key, required this.rating});

  final double rating;

  /// Draws full, half and empty stars.
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star
                : (rating >= i - 0.5 ? Icons.star_half : Icons.star_border),
            size: DetailsSizes.star,
            color: AppColors.sand,
          ),
      ],
    );
  }
}
