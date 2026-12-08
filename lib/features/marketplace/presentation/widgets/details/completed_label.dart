// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// A grey "Completed" pill, shown when the deal is done.
class CompletedLabel extends StatelessWidget {
  /// Creates the label.
  const CompletedLabel({super.key});

  /// Draws the pill, as tall as a button.
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Container(
      height: AppSizes.buttonHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        AppLocalizations.of(context)!.completed,
        style: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(color: color.withValues(alpha: 0.65)),
      ),
    );
  }
}
