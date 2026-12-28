import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/hobby_look.dart';
import 'app_button.dart';
import 'hobby_patch.dart';
import 'pattern_box.dart';

/// Shown when a screen has nothing to list yet.
class EmptyState extends StatelessWidget {
  /// Creates the state. Give both [actionLabel] and [onAction] for a button.
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Draws a patch with the icon, the message and optional button.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: AppSizes.patchLarge,
              child: ClipPath(
                clipper: const ShapeBorderClipper(shape: patchShape),
                child: PatternBox(
                  look: hobbyLook(''),
                  child: Icon(
                    icon,
                    size: AppSizes.patchSmall,
                    color: AppColors.darkBrown,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
