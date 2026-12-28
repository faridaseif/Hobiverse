// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// A sand card asking the user to pick hobbies, shown until they do.
class PickHobbiesCard extends StatelessWidget {
  /// Creates the card. [onPick] opens the hobby picker.
  const PickHobbiesCard({super.key, required this.onPick});

  final VoidCallback onPick;

  /// Draws the title, the text and the button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    const ink = AppColors.darkBrown; // sand is light in both modes

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.sand,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.feedPickTitle,
              style: text.titleMedium!.copyWith(color: ink),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.feedPickBody,
                style: text.bodyMedium!.copyWith(color: ink)),
            const SizedBox(height: AppSpacing.sm),
            ElevatedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.interests_outlined),
              label: Text(l10n.feedPickButton),
            ),
          ],
        ),
      ),
    );
  }
}
