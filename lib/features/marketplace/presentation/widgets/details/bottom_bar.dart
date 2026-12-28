// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';

/// The white bar with a soft top shadow that holds the action buttons.
class BottomBar extends StatelessWidget {
  /// Creates the bar around a row of [children].
  const BottomBar({super.key, required this.children});

  final List<Widget> children;

  /// Draws the bar above the phone's bottom edge.
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBrown.withValues(alpha: 0.1),
            blurRadius: AppSpacing.md,
            offset: const Offset(0, -AppSpacing.xs),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
              child: Row(children: children),
            ),
          ),
        ),
      ),
    );
  }
}
