// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/data/models/hobby.dart';
import '../../../discovery/presentation/screens/discovery_entry.dart';

/// "Try something new": patches of hobbies you don't have yet, leading to the
/// guides, and the starter kit below.
class DiscoverShortcuts extends StatelessWidget {
  /// Creates the panel. [suggestions] are hobbies the user has not picked.
  const DiscoverShortcuts({super.key, required this.suggestions});

  final List<Hobby> suggestions;

  // One tappable line: title, short text and an arrow.
  Widget _line(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
    required VoidCallback onTap,
  }) {
    final ink = hobbyLook('plants').ink;
    final text = Theme.of(context).textTheme;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: ink),
      title: Text(title, style: text.titleMedium!.copyWith(color: ink)),
      subtitle: Text(body, style: text.bodySmall!.copyWith(color: ink)),
      trailing: Icon(Icons.arrow_forward_rounded, color: ink),
    );
  }

  /// Draws the panel in sage with a few overlapping patches.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = hobbyLook('plants');
    final shown = suggestions.take(5).toList();
    const step = AppSizes.patch - AppSpacing.md;

    return Card(
      margin: EdgeInsets.zero,
      child: PatternBox(
        look: look,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  l10n.feedTryNew,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall!
                      .copyWith(color: look.ink),
                ),
              ),
              if (shown.isNotEmpty)
                SizedBox(
                  height: AppSizes.patch,
                  child: Stack(
                    children: [
                      for (var i = 0; i < shown.length; i++)
                        PositionedDirectional(
                          start: AppSpacing.md + i * step,
                          child: HobbyPatch(look: hobbyLook(shown[i].slug)),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              _line(
                context,
                icon: Icons.explore_rounded,
                title: l10n.discoverTitle,
                body: l10n.feedDiscoverBody,
                onTap: () => openDiscover(context),
              ),
              _line(
                context,
                icon: Icons.shopping_bag_rounded,
                title: l10n.starterKitTitle,
                body: l10n.feedKitBody,
                onTap: () => openStarterKit(context),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
