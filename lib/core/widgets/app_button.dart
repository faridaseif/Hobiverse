import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// The main pill button. Shows a spinner and ignores taps while loading.
class AppButton extends StatelessWidget {
  /// Creates a button. Pass `onPressed: null` to disable it.
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  /// Draws the button with its label, optional icon or spinner.
  @override
  Widget build(BuildContext context) {
    Widget? leading;
    if (isLoading) {
      leading = const SizedBox.square(
        dimension: AppSizes.spinner,
        child: CircularProgressIndicator(strokeWidth: AppSizes.spinnerStroke),
      );
    } else if (icon != null) {
      leading = Icon(icon);
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
