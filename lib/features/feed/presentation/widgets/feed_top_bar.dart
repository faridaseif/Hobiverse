// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';

/// "Hobiverse" with the tagline, the edit-hobbies button and the theme toggle.
class FeedTopBar extends StatelessWidget {
  /// Creates the bar. [onEditHobbies] opens the hobby picker.
  const FeedTopBar({super.key, required this.onEditHobbies});

  final VoidCallback onEditHobbies;

  /// Draws the title on the start side and the buttons on the end side.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.appTitle, style: text.headlineSmall),
              Text(l10n.tagline, style: text.bodySmall),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.feedEditHobbies,
          icon: const Icon(Icons.interests_outlined),
          onPressed: onEditHobbies,
        ),
        const SizedBox(width: AppSpacing.xs),
        const ThemeToggleButton(),
      ],
    );
  }
}
