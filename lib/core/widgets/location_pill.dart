import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A white pill with a pin, a place name and a small arrow.
class LocationPill extends StatelessWidget {
  /// Creates the pill.
  const LocationPill({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  /// Draws the pill; long names are cut with "…".
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                size: AppSizes.smallIcon,
                color: AppColors.terracotta,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, size: AppSizes.smallIcon),
            ],
          ),
        ),
      ),
    );
  }
}
