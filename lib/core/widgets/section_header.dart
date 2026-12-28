import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'stitches.dart';

/// A section title with a few stitches under it, with an optional widget (link or button) at the end.
class SectionHeader extends StatelessWidget {
  /// Creates the header.
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  /// Draws the title and the trailing widget on one line.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(
                width: AppSpacing.xl,
                child: Stitches(color: AppColors.terracotta),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
