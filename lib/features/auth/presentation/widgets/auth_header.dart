// Owner: M4.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../l10n/app_localizations.dart';

/// A row of club patches with the app name, tagline and a screen title.
class AuthHeader extends StatelessWidget {
  /// Creates the header with a [title] like "Welcome back".
  const AuthHeader({super.key, required this.title});

  final String title;

  static const _clubs = ['crochet', 'lego', 'plants', 'gaming', 'baking'];

  /// Draws the photo with the name over a dark fade, then the title.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final look = hobbyLook('music');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: PatternBox(
            look: look,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A row of club patches, each overlapping the one before.
                  SizedBox(
                    height: AppSizes.patch,
                    child: Stack(
                      children: [
                        for (var i = 0; i < _clubs.length; i++)
                          PositionedDirectional(
                            start: i * (AppSizes.patch - AppSpacing.lg),
                            child: HobbyPatch(look: hobbyLook(_clubs[i])),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.appTitle,
                    style: text.displaySmall!.copyWith(color: look.ink),
                  ),
                  Text(
                    l10n.tagline,
                    style: text.bodyLarge!.copyWith(color: look.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(title, style: text.headlineSmall),
      ],
    );
  }
}
