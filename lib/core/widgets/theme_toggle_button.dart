import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_mode_provider.dart';

/// A round white button: a moon in light mode, a sun in dark mode.
/// Put it at the top of each main screen.
class ThemeToggleButton extends ConsumerWidget {
  /// Creates the button.
  const ThemeToggleButton({super.key});

  /// Draws the icon for the mode you would switch to.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return IconButton(
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkBrown,
        fixedSize: const Size.square(AppSizes.roundButton),
        minimumSize: const Size.square(AppSizes.roundButton),
        padding: EdgeInsets.zero,
      ),
      iconSize: AppSizes.smallIcon,
      tooltip: isDark ? l10n.lightMode : l10n.darkMode,
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
    );
  }
}
