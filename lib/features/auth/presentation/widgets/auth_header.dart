// Owner: M4.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// The banner photo with the app name, tagline and a screen title.
class AuthHeader extends StatelessWidget {
  /// Creates the header with a [title] like "Welcome back".
  const AuthHeader({super.key, required this.title});

  final String title;

  /// Draws the photo with the name over a dark fade, then the title.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            height: AppSizes.bannerHeight,
            color: AppColors.darkBrown, // shows if the photo cannot load
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/banner.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => const SizedBox(),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.darkBrown.withValues(alpha: 0.9),
                        AppColors.darkBrown.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appTitle,
                        style: text.headlineMedium
                            ?.copyWith(color: AppColors.cream),
                      ),
                      Text(
                        l10n.tagline,
                        style: text.bodyMedium?.copyWith(color: AppColors.sand),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(title, style: text.headlineSmall),
      ],
    );
  }
}
