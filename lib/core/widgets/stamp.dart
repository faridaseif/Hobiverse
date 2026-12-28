import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A tilted ink stamp, like the one at a door: "You're going", "Sold".
class Stamp extends StatelessWidget {
  /// Creates the stamp.
  const Stamp({super.key, required this.label, this.color = AppColors.sage});

  final String label;
  final Color color;

  /// Draws the label in a double frame; it lands with a small bounce.
  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium!;
    final stamp = Transform.rotate(
      angle: -0.12,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.white),
            borderRadius: BorderRadius.circular(AppSpacing.xs),
          ),
          child: Text(label, style: style.copyWith(color: AppColors.white)),
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return stamp;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.6, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      child: stamp,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
    );
  }
}
