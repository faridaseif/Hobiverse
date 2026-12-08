// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';

/// Grey boxes in the shape of the cards, shown while listings load.
class LoadingBoxes extends StatelessWidget {
  /// Creates the placeholder boxes.
  const LoadingBoxes({super.key});

  @override
  Widget build(BuildContext context) {
    final color =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final box = Container(
      height: AppSizes.listingCardHeight,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
    );

    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          Row(
            children: [
              Expanded(child: box),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: box),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
